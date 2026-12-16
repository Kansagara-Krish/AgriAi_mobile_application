import datetime
import hashlib
import hmac
import logging
import secrets
from types import SimpleNamespace
from typing import Annotated, Any

from fastapi import APIRouter, Depends, HTTPException, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from app.api.deps import get_db, get_email_service, get_mongo_auth, get_whatsapp_service
from app.core.config import settings
from app.models.db_models import FarmerProfile, PasswordResetToken, User
from app.schemas.auth import (
    FarmerProfileUpdate,
    ForgotPasswordRequest,
    LoginRequest,
    PasswordResetResponse,
    RegisterResponse,
    RegisterRequest,
    ResetPasswordRequest,
    TokenResponse,
    UserResponse,
    VerifyResetCodeRequest,
)
from app.services.auth_service import (
    create_access_token,
    get_active_user,
    hash_password,
    revoke_token,
    verify_password,
)
from app.services.mongo_auth_service import MongoAuthService
from app.services.email_service import EmailService, EmailServiceError
from app.services.whatsapp_service import WhatsAppService, WhatsAppServiceError

router = APIRouter(prefix="/auth", tags=["Authentication"])
bearer_scheme = HTTPBearer(auto_error=False)
logger = logging.getLogger("agriai.auth")
PASSWORD_RESET_MESSAGE = (
    "If an account exists for that email, a password reset code will be sent."
)
INVALID_RESET_CODE = "invalid_or_expired_reset_code"


def _utcnow() -> datetime.datetime:
    return datetime.datetime.now(datetime.timezone.utc).replace(tzinfo=None)


def _password_reset_code_hash(user_id: int, email: str, code: str) -> str:
    secret = settings.AUTH_SECRET_KEY
    if len(secret) < 32:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="authentication_not_configured",
        )
    message = f"password-reset:{user_id}:{email}:{code}".encode()
    return hmac.new(secret.encode(), message, hashlib.sha256).hexdigest()


def _issue_sql_reset_code(
    db: Session,
    user: User,
    email: str,
    now: datetime.datetime,
) -> tuple[str, str] | None:
    reset = db.get(PasswordResetToken, user.id)
    if (
        reset is not None
        and reset.expires_at > now
        and (now - reset.created_at).total_seconds()
        < settings.EMAIL_RESET_RESEND_COOLDOWN_SECONDS
    ):
        return None

    code = f"{secrets.randbelow(100_000_000):08d}"
    code_hash = _password_reset_code_hash(user.id, email, code)
    if reset is None:
        reset = PasswordResetToken(
            user_id=user.id,
            code_hash=code_hash,
            created_at=now,
            expires_at=now
            + datetime.timedelta(minutes=settings.EMAIL_RESET_CODE_TTL_MINUTES),
            attempts=0,
        )
        db.add(reset)
    else:
        reset.code_hash = code_hash
        reset.created_at = now
        reset.expires_at = now + datetime.timedelta(
            minutes=settings.EMAIL_RESET_CODE_TTL_MINUTES
        )
        reset.attempts = 0
    db.commit()
    return code, code_hash


def _issue_mongo_reset_code(
    mongo_auth: MongoAuthService,
    user_id: int,
    email: str,
    now: datetime.datetime,
) -> tuple[str, str] | None:
    reset = mongo_auth.password_reset_tokens.find_one({"user_id": user_id})
    if (
        reset is not None
        and reset["expires_at"] > now
        and (now - reset["created_at"]).total_seconds()
        < settings.EMAIL_RESET_RESEND_COOLDOWN_SECONDS
    ):
        return None

    code = f"{secrets.randbelow(100_000_000):08d}"
    code_hash = _password_reset_code_hash(user_id, email, code)
    mongo_auth.password_reset_tokens.replace_one(
        {"user_id": user_id},
        {
            "user_id": user_id,
            "code_hash": code_hash,
            "created_at": now,
            "expires_at": now
            + datetime.timedelta(minutes=settings.EMAIL_RESET_CODE_TTL_MINUTES),
            "attempts": 0,
        },
        upsert=True,
    )
    return code, code_hash


def _invalid_reset_code() -> HTTPException:
    return HTTPException(
        status_code=status.HTTP_400_BAD_REQUEST,
        detail=INVALID_RESET_CODE,
    )


def _as_user_response(user: Any, profile: Any) -> UserResponse:
    if isinstance(user, dict):
        user_id = user.get("id")
        user_email = user.get("email")
        user_role = user.get("role", "farmer")
        user_created_at = user.get("created_at")
    else:
        user_id = user.id
        user_email = user.email
        user_role = user.role
        user_created_at = user.created_at

    if profile is None:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="farmer_profile_missing",
        )

    if isinstance(profile, dict):
        return UserResponse(
            id=int(user_id),
            full_name=profile.get("full_name", ""),
            email=user_email,
            mobile_number=profile.get("mobile_number", ""),
            country=profile.get("country", "India"),
            state=profile.get("state", "Gujarat"),
            district=profile.get("district"),
            village_city=profile.get("village_city"),
            preferred_language=profile.get("preferred_language", "en"),
            whatsapp_opt_in=bool(profile.get("whatsapp_opt_in", False)),
            role=user_role,
            created_at=user_created_at,
            farm_name=profile.get("farm_name"),
            crops_cultivated=profile.get("crops_cultivated"),
            farm_size=profile.get("farm_size"),
            irrigation_method=profile.get("irrigation_method"),
            farming_experience=profile.get("farming_experience"),
        )

    return UserResponse(
        id=user.id,
        full_name=profile.full_name,
        email=user.email,
        mobile_number=profile.mobile_number,
        country=profile.country,
        state=profile.state,
        district=profile.district,
        village_city=profile.village_city,
        preferred_language=profile.preferred_language,
        whatsapp_opt_in=bool(getattr(profile, "whatsapp_opt_in", False)),
        role=user.role,
        created_at=user.created_at,
        farm_name=profile.farm_name,
        crops_cultivated=profile.crops_cultivated,
        farm_size=profile.farm_size,
        irrigation_method=profile.irrigation_method,
        farming_experience=profile.farming_experience,
    )


def extract_user_identity(target: Any) -> Any:
    """Normalizes SQLite User ORM model and MongoDB (user_dict, profile_dict) tuple."""
    if isinstance(target, tuple) and len(target) == 2 and isinstance(target[0], dict):
        user_dict = target[0]
        return SimpleNamespace(
            id=user_dict.get("id"),
            email=user_dict.get("email"),
            role=user_dict.get("role", "farmer"),
        )
    if isinstance(target, dict):
        return SimpleNamespace(
            id=target.get("id"),
            email=target.get("email"),
            role=target.get("role", "farmer"),
        )
    return target


def get_current_user(
    credentials: Annotated[HTTPAuthorizationCredentials | None, Depends(bearer_scheme)],
    mongo_auth: Annotated[MongoAuthService | None, Depends(get_mongo_auth)],
    db: Session = Depends(get_db),
) -> tuple[Any, dict]:
    if credentials is None or credentials.scheme.lower() != "bearer":
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="authentication_required",
            headers={"WWW-Authenticate": "Bearer"},
        )
    if mongo_auth is not None:
        user, profile, claims = mongo_auth.get_user_from_token(credentials.credentials)
        return (user, profile), claims

    return get_active_user(db, credentials.credentials)


def get_optional_current_user(
    credentials: Annotated[HTTPAuthorizationCredentials | None, Depends(bearer_scheme)],
    mongo_auth: Annotated[MongoAuthService | None, Depends(get_mongo_auth)],
    db: Session = Depends(get_db),
) -> tuple[Any, dict] | None:
    if credentials is None:
        return None
    return get_current_user(credentials, mongo_auth, db)


def _send_registration_whatsapp(
    service: WhatsAppService,
    payload: RegisterRequest,
) -> bool:
    if not payload.whatsapp_opt_in:
        return False
    if not service.is_configured:
        logger.info("WhatsApp registration confirmation skipped because delivery is not configured.")
        return False
    try:
        service.send_registration_confirmation(
            payload.mobile_number,
            payload.full_name,
            payload.preferred_language,
        )
        return True
    except WhatsAppServiceError:
        logger.exception("Could not send the AgriAI registration WhatsApp confirmation.")
        return False


@router.post(
    "/register",
    response_model=RegisterResponse,
    status_code=status.HTTP_201_CREATED,
)
def register(
    payload: RegisterRequest,
    mongo_auth: Annotated[MongoAuthService | None, Depends(get_mongo_auth)],
    db: Session = Depends(get_db),
    whatsapp_service: WhatsAppService = Depends(get_whatsapp_service),
) -> RegisterResponse:
    if mongo_auth is not None:
        user_doc, profile_doc = mongo_auth.create_user_and_profile(
            email=payload.email,
            password=payload.password,
            full_name=payload.full_name,
            mobile_number=payload.mobile_number,
            country=payload.country,
            state=payload.state,
            district=payload.district,
            village_city=payload.village_city,
            preferred_language=payload.preferred_language,
            whatsapp_opt_in=payload.whatsapp_opt_in,
        )
        user_response = _as_user_response(user_doc, profile_doc)
        whatsapp_sent = _send_registration_whatsapp(whatsapp_service, payload)
        return RegisterResponse(
            **user_response.model_dump(),
            welcome_email_sent=False,
            whatsapp_confirmation_sent=whatsapp_sent,
        )

    if db.query(User.id).filter(User.email == payload.email).first():
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="account_already_exists",
        )
    if db.query(FarmerProfile.user_id).filter(
        FarmerProfile.mobile_number == payload.mobile_number
    ).first():
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="mobile_number_already_exists",
        )

    user = User(
        email=payload.email,
        password_hash=hash_password(payload.password),
        role="farmer",
    )
    db.add(user)
    try:
        db.flush()
        db.add(
            FarmerProfile(
                user_id=user.id,
                full_name=payload.full_name,
                mobile_number=payload.mobile_number,
                country=payload.country,
                state=payload.state,
                district=payload.district,
                village_city=payload.village_city,
                preferred_language=payload.preferred_language,
                whatsapp_opt_in=payload.whatsapp_opt_in,
            )
        )
        db.commit()
        db.refresh(user)
    except IntegrityError:
        db.rollback()
        if db.query(FarmerProfile.user_id).filter(
            FarmerProfile.mobile_number == payload.mobile_number
        ).first():
            raise HTTPException(
                status_code=status.HTTP_409_CONFLICT,
                detail="mobile_number_already_exists",
            )
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="account_already_exists",
        )
    profile = db.get(FarmerProfile, user.id)
    user_response = _as_user_response(user, profile)
    whatsapp_sent = _send_registration_whatsapp(whatsapp_service, payload)
    return RegisterResponse(
        **user_response.model_dump(),
        welcome_email_sent=False,
        whatsapp_confirmation_sent=whatsapp_sent,
    )


@router.post("/login", response_model=TokenResponse)
def login(
    payload: LoginRequest,
    mongo_auth: Annotated[MongoAuthService | None, Depends(get_mongo_auth)],
    db: Session = Depends(get_db)
) -> TokenResponse:
    if mongo_auth is not None:
        user, profile, token, expires_in = mongo_auth.authenticate(payload.email, payload.password)
        return TokenResponse(
            access_token=token,
            expires_in=expires_in,
            user=_as_user_response(user, profile),
        )

    user = db.query(User).filter(User.email == payload.email).first()
    if user is None or not user.is_active or not verify_password(payload.password, user.password_hash):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="invalid_email_or_password",
            headers={"WWW-Authenticate": "Bearer"},
        )
    token, expires_in = create_access_token(user)
    profile = db.get(FarmerProfile, user.id)
    return TokenResponse(
        access_token=token,
        expires_in=expires_in,
        user=_as_user_response(user, profile),
    )


@router.get("/me", response_model=UserResponse)
def get_me(
    current: tuple[Any, dict] = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> UserResponse:
    target = current[0]
    if isinstance(target, tuple) and len(target) == 2:
        return _as_user_response(target[0], target[1])
    return _as_user_response(target, db.get(FarmerProfile, target.id))


@router.put("/profile", response_model=UserResponse)
def update_profile(
    payload: FarmerProfileUpdate,
    mongo_auth: Annotated[MongoAuthService | None, Depends(get_mongo_auth)],
    current: tuple[Any, dict] = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> UserResponse:
    target = current[0]
    if isinstance(target, tuple) and len(target) == 2 and mongo_auth is not None:
        user_dict = target[0]
        user_id = user_dict["id"]
        updates = payload.model_dump(exclude_unset=True)
        email = updates.pop("email", None)
        updated_user, updated_profile = mongo_auth.update_profile(
            user_id,
            updates,
            email=email,
        )
        return _as_user_response(updated_user, updated_profile)

    updates = payload.model_dump(exclude_unset=True)
    email = updates.pop("email", None)
    if email is not None and email != target.email:
        existing_user = db.query(User).filter(User.email == email).first()
        if existing_user is not None and existing_user.id != target.id:
            raise HTTPException(
                status_code=status.HTTP_409_CONFLICT,
                detail="account_already_exists",
            )
        target.email = email
    mobile_number = updates.get("mobile_number")
    if mobile_number is not None and db.query(FarmerProfile.user_id).filter(
        FarmerProfile.mobile_number == mobile_number,
        FarmerProfile.user_id != target.id,
    ).first():
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="mobile_number_already_exists",
        )

    profile = db.get(FarmerProfile, target.id)
    if profile is None:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="farmer_profile_missing",
        )
    for field, value in updates.items():
        setattr(profile, field, value)
    try:
        db.commit()
    except IntegrityError as error:
        db.rollback()
        if email is not None and "email" in str(error.orig):
            raise HTTPException(
                status_code=status.HTTP_409_CONFLICT,
                detail="account_already_exists",
            ) from error
        if mobile_number is not None and "mobile_number" in str(error.orig):
            raise HTTPException(
                status_code=status.HTTP_409_CONFLICT,
                detail="mobile_number_already_exists",
            ) from error
        raise
    db.refresh(profile)
    return _as_user_response(target, profile)


@router.post("/logout", status_code=status.HTTP_204_NO_CONTENT)
def logout(
    mongo_auth: Annotated[MongoAuthService | None, Depends(get_mongo_auth)],
    current: tuple[Any, dict] = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> None:
    claims = current[1]
    if mongo_auth is not None:
        mongo_auth.revoke_token(claims["token_id"], claims["expires_at"])
    else:
        revoke_token(db, claims["token_id"], claims["expires_at"])


@router.post("/forgot-password", response_model=PasswordResetResponse)
def forgot_password(
    payload: ForgotPasswordRequest,
    mongo_auth: Annotated[MongoAuthService | None, Depends(get_mongo_auth)],
    db: Session = Depends(get_db),
    email_service: EmailService = Depends(get_email_service),
) -> PasswordResetResponse:
    if len(settings.AUTH_SECRET_KEY) < 32:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="authentication_not_configured",
        )
    if not email_service.is_configured:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="email_service_not_configured",
        )

    if mongo_auth is not None:
        user = mongo_auth.users.find_one({"email": payload.email})
        if user is None:
            return PasswordResetResponse(message=PASSWORD_RESET_MESSAGE)
        profile = mongo_auth.profiles.find_one({"user_id": user["id"]}) or {}
        reset_details = _issue_mongo_reset_code(
            mongo_auth,
            int(user["id"]),
            payload.email,
            _utcnow(),
        )
        user_id = int(user["id"])
        farmer_name = profile.get("full_name", "Farmer")
    else:
        user = db.query(User).filter(User.email == payload.email).first()
        if user is None:
            return PasswordResetResponse(message=PASSWORD_RESET_MESSAGE)
        profile = db.get(FarmerProfile, user.id)
        reset_details = _issue_sql_reset_code(
            db,
            user,
            payload.email,
            _utcnow(),
        )
        user_id = user.id
        farmer_name = profile.full_name if profile else "Farmer"

    if reset_details is None:
        return PasswordResetResponse(message=PASSWORD_RESET_MESSAGE)

    code, code_hash = reset_details
    try:
        email_service.send_password_reset_code(
            payload.email,
            farmer_name,
            code,
        )
    except EmailServiceError:
        logger.exception("Could not deliver a password reset email.")
        if mongo_auth is not None:
            mongo_auth.password_reset_tokens.delete_one(
                {"user_id": user_id, "code_hash": code_hash}
            )
        else:
            reset = db.get(PasswordResetToken, user_id)
            if reset is not None and hmac.compare_digest(reset.code_hash, code_hash):
                db.delete(reset)
                db.commit()
    return PasswordResetResponse(message=PASSWORD_RESET_MESSAGE)


@router.post("/verify-reset-code", response_model=PasswordResetResponse)
def verify_reset_code(
    payload: VerifyResetCodeRequest,
    mongo_auth: Annotated[MongoAuthService | None, Depends(get_mongo_auth)],
    db: Session = Depends(get_db),
) -> PasswordResetResponse:
    now = _utcnow()
    if mongo_auth is not None:
        user = mongo_auth.users.find_one({"email": payload.email})
        if user is None:
            raise _invalid_reset_code()
        user_id = int(user["id"])
        reset = mongo_auth.password_reset_tokens.find_one({"user_id": user_id})
        if (
            reset is None
            or reset["expires_at"] <= now
            or reset["attempts"] >= settings.EMAIL_RESET_CODE_MAX_ATTEMPTS
        ):
            mongo_auth.password_reset_tokens.delete_one({"user_id": user_id})
            raise _invalid_reset_code()

        submitted_hash = _password_reset_code_hash(
            user_id,
            payload.email,
            payload.code,
        )
        if not hmac.compare_digest(reset["code_hash"], submitted_hash):
            attempts = reset["attempts"] + 1
            if attempts >= settings.EMAIL_RESET_CODE_MAX_ATTEMPTS:
                mongo_auth.password_reset_tokens.delete_one(
                    {"user_id": user_id, "code_hash": reset["code_hash"]}
                )
            else:
                mongo_auth.password_reset_tokens.update_one(
                    {
                        "user_id": user_id,
                        "code_hash": reset["code_hash"],
                        "attempts": reset["attempts"],
                    },
                    {"$inc": {"attempts": 1}},
                )
            raise _invalid_reset_code()
    else:
        user = db.query(User).filter(User.email == payload.email).first()
        if user is None:
            raise _invalid_reset_code()
        reset = db.get(PasswordResetToken, user.id)
        if (
            reset is None
            or reset.expires_at <= now
            or reset.attempts >= settings.EMAIL_RESET_CODE_MAX_ATTEMPTS
        ):
            if reset is not None:
                db.delete(reset)
                db.commit()
            raise _invalid_reset_code()

        submitted_hash = _password_reset_code_hash(
            user.id,
            payload.email,
            payload.code,
        )
        if not hmac.compare_digest(reset.code_hash, submitted_hash):
            reset.attempts += 1
            if reset.attempts >= settings.EMAIL_RESET_CODE_MAX_ATTEMPTS:
                db.delete(reset)
            db.commit()
            raise _invalid_reset_code()

    return PasswordResetResponse(message="reset_code_verified")


@router.post("/reset-password", response_model=PasswordResetResponse)
def reset_password(
    payload: ResetPasswordRequest,
    mongo_auth: Annotated[MongoAuthService | None, Depends(get_mongo_auth)],
    db: Session = Depends(get_db),
) -> PasswordResetResponse:
    now = _utcnow()
    if mongo_auth is not None:
        user = mongo_auth.users.find_one({"email": payload.email})
        if user is None:
            raise _invalid_reset_code()
        user_id = int(user["id"])
        reset = mongo_auth.password_reset_tokens.find_one({"user_id": user_id})
        if (
            reset is None
            or reset["expires_at"] <= now
            or reset["attempts"] >= settings.EMAIL_RESET_CODE_MAX_ATTEMPTS
        ):
            mongo_auth.password_reset_tokens.delete_one({"user_id": user_id})
            raise _invalid_reset_code()

        submitted_hash = _password_reset_code_hash(
            user_id,
            payload.email,
            payload.code,
        )
        if not hmac.compare_digest(reset["code_hash"], submitted_hash):
            attempts = reset["attempts"] + 1
            if attempts >= settings.EMAIL_RESET_CODE_MAX_ATTEMPTS:
                mongo_auth.password_reset_tokens.delete_one(
                    {"user_id": user_id, "code_hash": reset["code_hash"]}
                )
            else:
                mongo_auth.password_reset_tokens.update_one(
                    {
                        "user_id": user_id,
                        "code_hash": reset["code_hash"],
                        "attempts": reset["attempts"],
                    },
                    {"$inc": {"attempts": 1}},
                )
            raise _invalid_reset_code()

        consumed = mongo_auth.password_reset_tokens.delete_one(
            {
                "user_id": user_id,
                "code_hash": reset["code_hash"],
                "attempts": reset["attempts"],
            }
        )
        if consumed.deleted_count != 1:
            raise _invalid_reset_code()
        updated = mongo_auth.users.update_one(
            {"id": user_id},
            {
                "$set": {"password_hash": hash_password(payload.new_password)},
                "$inc": {"auth_version": 1},
            },
        )
        if updated.matched_count != 1:
            raise _invalid_reset_code()
    else:
        user = db.query(User).filter(User.email == payload.email).first()
        if user is None:
            raise _invalid_reset_code()
        reset = db.get(PasswordResetToken, user.id)
        if (
            reset is None
            or reset.expires_at <= now
            or reset.attempts >= settings.EMAIL_RESET_CODE_MAX_ATTEMPTS
        ):
            if reset is not None:
                db.delete(reset)
                db.commit()
            raise _invalid_reset_code()

        submitted_hash = _password_reset_code_hash(
            user.id,
            payload.email,
            payload.code,
        )
        if not hmac.compare_digest(reset.code_hash, submitted_hash):
            reset.attempts += 1
            if reset.attempts >= settings.EMAIL_RESET_CODE_MAX_ATTEMPTS:
                db.delete(reset)
            db.commit()
            raise _invalid_reset_code()

        consumed = (
            db.query(PasswordResetToken)
            .filter(
                PasswordResetToken.user_id == user.id,
                PasswordResetToken.code_hash == reset.code_hash,
                PasswordResetToken.expires_at > now,
                PasswordResetToken.attempts < settings.EMAIL_RESET_CODE_MAX_ATTEMPTS,
            )
            .delete(synchronize_session=False)
        )
        if consumed != 1:
            db.rollback()
            raise _invalid_reset_code()
        user.password_hash = hash_password(payload.new_password)
        user.auth_version += 1
        db.commit()

    return PasswordResetResponse(message="password_reset_success")
