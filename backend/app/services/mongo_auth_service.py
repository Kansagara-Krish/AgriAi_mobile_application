import datetime
import uuid
from typing import Dict, Any, Optional, Tuple
import jwt
from argon2 import PasswordHasher
from argon2.exceptions import InvalidHashError, VerificationError, VerifyMismatchError
from fastapi import HTTPException, status
from pymongo.database import Database
from pymongo.errors import DuplicateKeyError

from app.core.config import settings
from app.services.auth_service import ACCESS_TOKEN_EXPIRE_MINUTES

password_hasher = PasswordHasher()


def hash_password(password: str) -> str:
    return password_hasher.hash(password)


def verify_password(password: str, password_hash: str) -> bool:
    try:
        return password_hasher.verify(password_hash, password)
    except (VerifyMismatchError, InvalidHashError, VerificationError):
        return False


class MongoAuthService:
    """
    MongoDB Atlas authentication & farmer profile management service.
    """

    def __init__(self, db: Database):
        self.db = db
        self.users = db["users"]
        self.profiles = db["farmer_profiles"]
        self.revoked_tokens = db["revoked_tokens"]
        self.password_reset_tokens = db["password_reset_tokens"]
        self.counters = db["counters"]

    def _get_next_user_id(self) -> int:
        last_user = self.users.find_one(sort=[("id", -1)])
        current_max = int(last_user.get("id", 0)) if last_user and isinstance(last_user.get("id"), (int, float)) else 0
        self.counters.find_one_and_update(
            {"_id": "user_id"},
            {"$max": {"seq": current_max}},
            upsert=True
        )
        doc = self.counters.find_one_and_update(
            {"_id": "user_id"},
            {"$inc": {"seq": 1}},
            upsert=True,
            return_document=True
        )
        return int(doc["seq"])

    def create_user_and_profile(
        self,
        email: str,
        password: str,
        full_name: str,
        mobile_number: str,
        country: str = "India",
        state: str = "Gujarat",
        district: Optional[str] = None,
        village_city: Optional[str] = None,
        preferred_language: str = "en",
        whatsapp_opt_in: bool = False,
        role: str = "farmer",
        farm_name: Optional[str] = None,
        crops_cultivated: Optional[str] = None,
        farm_size: Optional[float] = None,
        irrigation_method: Optional[str] = None,
        farming_experience: Optional[int] = None
    ) -> Tuple[Dict[str, Any], Dict[str, Any]]:
        clean_email = email.strip().lower()
        if self.users.find_one({"email": clean_email}):
            raise HTTPException(
                status_code=status.HTTP_409_CONFLICT,
                detail="account_already_exists",
            )
        if self.profiles.find_one({"mobile_number": mobile_number}):
            raise HTTPException(
                status_code=status.HTTP_409_CONFLICT,
                detail="mobile_number_already_exists",
            )

        user_id = self._get_next_user_id()
        now = datetime.datetime.utcnow()

        user_doc = {
            "id": user_id,
            "email": clean_email,
            "password_hash": hash_password(password),
            "role": role,
            "created_at": now,
            "is_active": True,
            "auth_version": 0,
        }
        try:
            self.users.insert_one(user_doc)
        except DuplicateKeyError as error:
            raise HTTPException(
                status_code=status.HTTP_409_CONFLICT,
                detail="account_already_exists",
            ) from error

        profile_doc = {
            "user_id": user_id,
            "full_name": full_name,
            "mobile_number": mobile_number,
            "whatsapp_opt_in": bool(whatsapp_opt_in),
            "country": country,
            "state": state,
            "district": district,
            "village_city": village_city,
            "preferred_language": preferred_language,
            "farm_name": farm_name,
            "crops_cultivated": crops_cultivated,
            "farm_size": farm_size,
            "irrigation_method": irrigation_method,
            "farming_experience": farming_experience
        }
        try:
            self.profiles.insert_one(profile_doc)
        except DuplicateKeyError as error:
            self.users.delete_one({"id": user_id})
            if "mobile_number" in (error.details or {}).get("keyPattern", {}):
                raise HTTPException(
                    status_code=status.HTTP_409_CONFLICT,
                    detail="mobile_number_already_exists",
                ) from error
            raise HTTPException(
                status_code=status.HTTP_409_CONFLICT,
                detail="account_already_exists",
            ) from error
        return user_doc, profile_doc

    def authenticate(self, email: str, password: str) -> Tuple[Dict[str, Any], Dict[str, Any], str, int]:
        clean_email = email.strip().lower()
        user = self.users.find_one({"email": clean_email})
        if not user or not user.get("is_active", True) or not verify_password(password, user["password_hash"]):
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="invalid_email_or_password",
                headers={"WWW-Authenticate": "Bearer"},
            )

        token, expires_in = self.create_token(user)
        profile = self.profiles.find_one({"user_id": user["id"]}) or {
            "user_id": user["id"],
            "full_name": "Farmer",
            "mobile_number": "",
            "country": "India",
            "state": "Gujarat",
            "district": None,
            "village_city": None,
            "preferred_language": "en"
        }
        return user, profile, token, expires_in

    def create_token(self, user: Dict[str, Any]) -> Tuple[str, int]:
        secret = settings.AUTH_SECRET_KEY
        if len(secret) < 32:
            raise HTTPException(
                status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
                detail="authentication_not_configured",
            )
        expires = datetime.datetime.now(datetime.timezone.utc) + datetime.timedelta(minutes=ACCESS_TOKEN_EXPIRE_MINUTES)
        token = jwt.encode(
            {
                "sub": str(user["id"]),
                "jti": str(uuid.uuid4()),
                "iat": datetime.datetime.now(datetime.timezone.utc),
                "exp": expires,
                "ver": int(user.get("auth_version", 0)),
            },
            secret,
            algorithm="HS256",
        )
        return token, ACCESS_TOKEN_EXPIRE_MINUTES * 60

    def get_user_from_token(self, token: str) -> Tuple[Dict[str, Any], Dict[str, Any], Dict[str, Any]]:
        secret = settings.AUTH_SECRET_KEY
        try:
            claims = jwt.decode(token, secret, algorithms=["HS256"])
            user_id = int(claims["sub"])
            token_id = claims["jti"]
            expires_at = datetime.datetime.fromtimestamp(claims["exp"], tz=datetime.timezone.utc).replace(tzinfo=None)
        except (jwt.InvalidTokenError, KeyError, TypeError, ValueError):
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="invalid_or_expired_token",
                headers={"WWW-Authenticate": "Bearer"},
            )

        if self.revoked_tokens.find_one({"token_id": token_id}):
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="invalid_or_expired_token",
                headers={"WWW-Authenticate": "Bearer"},
            )

        user = self.users.find_one({"id": user_id})
        if (
            not user
            or not user.get("is_active", True)
            or int(claims.get("ver", 0)) != int(user.get("auth_version", 0))
        ):
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="invalid_or_expired_token",
                headers={"WWW-Authenticate": "Bearer"},
            )

        profile = self.profiles.find_one({"user_id": user_id}) or {
            "user_id": user_id,
            "full_name": "Farmer",
            "mobile_number": "",
            "country": "India",
            "state": "Gujarat",
            "preferred_language": "en"
        }
        return user, profile, {"token_id": token_id, "expires_at": expires_at}

    def update_profile(
        self,
        user_id: int,
        updates: Dict[str, Any],
        email: Optional[str] = None,
    ) -> Tuple[Dict[str, Any], Dict[str, Any]]:
        user = self.users.find_one({"id": user_id})
        if user is None:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="user_not_found",
            )
        if email is not None and email != user.get("email"):
            if self.users.find_one({"email": email, "id": {"$ne": user_id}}):
                raise HTTPException(
                    status_code=status.HTTP_409_CONFLICT,
                    detail="account_already_exists",
                )
            try:
                self.users.update_one({"id": user_id}, {"$set": {"email": email}})
            except DuplicateKeyError as error:
                raise HTTPException(
                    status_code=status.HTTP_409_CONFLICT,
                    detail="account_already_exists",
                ) from error
        try:
            self.profiles.update_one({"user_id": user_id}, {"$set": updates}, upsert=True)
        except DuplicateKeyError as error:
            if "mobile_number" in (error.details or {}).get("keyPattern", {}):
                raise HTTPException(
                    status_code=status.HTTP_409_CONFLICT,
                    detail="mobile_number_already_exists",
                ) from error
            raise
        return (
            self.users.find_one({"id": user_id}),
            self.profiles.find_one({"user_id": user_id}),
        )

    def revoke_token(self, token_id: str, expires_at: datetime.datetime):
        self.revoked_tokens.replace_one(
            {"token_id": token_id},
            {"token_id": token_id, "expires_at": expires_at},
            upsert=True
        )
