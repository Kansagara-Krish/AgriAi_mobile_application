from types import SimpleNamespace
from typing import Annotated, Any

from fastapi import APIRouter, Depends, HTTPException, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from app.api.deps import get_db, get_mongo_auth
from app.models.db_models import FarmerProfile, User
from app.schemas.auth import (
    FarmerProfileUpdate,
    ForgotPasswordRequest,
    LoginRequest,
    RegisterRequest,
    TokenResponse,
    UserResponse,
)
from app.services.auth_service import (
    create_access_token,
    get_active_user,
    hash_password,
    revoke_token,
    verify_password,
)
from app.services.mongo_auth_service import MongoAuthService

router = APIRouter(prefix="/auth", tags=["Authentication"])
bearer_scheme = HTTPBearer(auto_error=False)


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


@router.post("/register", response_model=UserResponse, status_code=status.HTTP_201_CREATED)
def register(
    payload: RegisterRequest,
    mongo_auth: Annotated[MongoAuthService | None, Depends(get_mongo_auth)],
    db: Session = Depends(get_db)
) -> UserResponse:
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
            preferred_language=payload.preferred_language
        )
        return _as_user_response(user_doc, profile_doc)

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
            )
        )
        db.commit()
        db.refresh(user)
    except IntegrityError:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="account_already_exists",
        )
    profile = db.get(FarmerProfile, user.id)
    return _as_user_response(user, profile)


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
        updated_profile = mongo_auth.update_profile(user_id, payload.model_dump(exclude_unset=True))
        return _as_user_response(user_dict, updated_profile)

    profile = db.get(FarmerProfile, target.id)
    if profile is None:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="farmer_profile_missing",
        )
    for field, value in payload.model_dump(exclude_unset=True).items():
        setattr(profile, field, value)
    db.commit()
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


@router.post("/forgot-password", status_code=status.HTTP_501_NOT_IMPLEMENTED)
def forgot_password(_: ForgotPasswordRequest) -> None:
    raise HTTPException(
        status_code=status.HTTP_501_NOT_IMPLEMENTED,
        detail="password_reset_not_configured",
    )
