import os
import uuid
from datetime import datetime, timedelta, timezone

import jwt
from argon2 import PasswordHasher
from argon2.exceptions import InvalidHashError, VerificationError, VerifyMismatchError
from fastapi import HTTPException, status
from sqlalchemy import delete
from sqlalchemy.orm import Session

from app.core.config import settings
from app.models.db_models import RevokedToken, User


password_hasher = PasswordHasher()
ACCESS_TOKEN_EXPIRE_MINUTES = int(os.getenv("AGRIAI_ACCESS_TOKEN_EXPIRE_MINUTES", "60"))
if not 1 <= ACCESS_TOKEN_EXPIRE_MINUTES <= 1440:
    raise ValueError("AGRIAI_ACCESS_TOKEN_EXPIRE_MINUTES must be between 1 and 1440")


def hash_password(password: str) -> str:
    return password_hasher.hash(password)


def verify_password(password: str, password_hash: str) -> bool:
    try:
        return password_hasher.verify(password_hash, password)
    except (VerifyMismatchError, InvalidHashError, VerificationError):
        return False


def create_access_token(user: User) -> tuple[str, int]:
    secret = settings.AUTH_SECRET_KEY
    if len(secret) < 32:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="authentication_not_configured",
        )
    now = datetime.now(timezone.utc)
    expires = now + timedelta(minutes=ACCESS_TOKEN_EXPIRE_MINUTES)
    token = jwt.encode(
        {
            "sub": str(user.id),
            "jti": str(uuid.uuid4()),
            "iat": now,
            "exp": expires,
            "ver": user.auth_version,
        },
        secret,
        algorithm="HS256",
    )
    return token, ACCESS_TOKEN_EXPIRE_MINUTES * 60


def get_active_user(db: Session, token: str) -> tuple[User, dict]:
    secret = settings.AUTH_SECRET_KEY
    if len(secret) < 32:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="authentication_not_configured",
        )

    try:
        claims = jwt.decode(token, secret, algorithms=["HS256"])
        user_id = int(claims["sub"])
        token_id = claims["jti"]
        auth_version = int(claims.get("ver", 0))
        expires_at = datetime.fromtimestamp(claims["exp"], tz=timezone.utc).replace(tzinfo=None)
    except (jwt.InvalidTokenError, KeyError, TypeError, ValueError):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="invalid_or_expired_token",
            headers={"WWW-Authenticate": "Bearer"},
        )

    if db.get(RevokedToken, token_id) is not None:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="invalid_or_expired_token",
            headers={"WWW-Authenticate": "Bearer"},
        )

    user = db.get(User, user_id)
    if (
        user is None
        or not user.is_active
        or auth_version != user.auth_version
    ):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="invalid_or_expired_token",
            headers={"WWW-Authenticate": "Bearer"},
        )
    return user, {"token_id": token_id, "expires_at": expires_at}


def revoke_token(db: Session, token_id: str, expires_at: datetime) -> None:
    now = datetime.now(timezone.utc).replace(tzinfo=None)
    db.execute(delete(RevokedToken).where(RevokedToken.expires_at < now))
    db.add(RevokedToken(token_id=token_id, expires_at=expires_at))
    db.commit()
