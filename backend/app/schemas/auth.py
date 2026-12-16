import re
from datetime import datetime
from typing import Literal

from pydantic import BaseModel, ConfigDict, Field, ValidationInfo, field_validator


class RegisterRequest(BaseModel):
    full_name: str = Field(min_length=1, max_length=120)
    email: str = Field(min_length=3, max_length=254)
    mobile_number: str = Field(min_length=10, max_length=20)
    password: str = Field(min_length=8, max_length=128)
    country: str = Field(default="India", min_length=1, max_length=80)
    state: str = Field(default="Gujarat", min_length=1, max_length=100)
    district: str | None = Field(default=None, max_length=100)
    village_city: str | None = Field(default=None, max_length=120)
    preferred_language: Literal["en", "gu", "hi"] = "en"
    whatsapp_opt_in: bool = False

    @field_validator("full_name", "country", "state", "district", "village_city")
    @classmethod
    def strip_profile_text(cls, value: str | None, info: ValidationInfo) -> str | None:
        if value is None:
            return None
        stripped = value.strip()
        if not stripped and info.field_name in {"full_name", "country", "state"}:
            raise ValueError("field cannot be empty")
        return stripped or None

    @field_validator("email")
    @classmethod
    def normalize_email(cls, value: str) -> str:
        email = value.strip().lower()
        if not re.fullmatch(r"[^@\s]+@[^@\s]+\.[^@\s]+", email):
            raise ValueError("invalid email")
        return email

    @field_validator("mobile_number")
    @classmethod
    def validate_mobile(cls, value: str) -> str:
        mobile = re.sub(r"[\s()-]", "", value)
        if not re.fullmatch(r"\+?[0-9]{10,15}", mobile):
            raise ValueError("invalid mobile number")
        return mobile

    @field_validator("password")
    @classmethod
    def validate_password(cls, value: str) -> str:
        if not (
            len(value) >= 8
            and re.search(r"[A-Z]", value)
            and re.search(r"[a-z]", value)
            and re.search(r"[0-9]", value)
        ):
            raise ValueError("password does not meet security requirements")
        return value


class LoginRequest(BaseModel):
    email: str = Field(min_length=3, max_length=254)
    password: str = Field(min_length=1, max_length=128)

    @field_validator("email")
    @classmethod
    def normalize_email(cls, value: str) -> str:
        email = value.strip().lower()
        if not re.fullmatch(r"[^@\s]+@[^@\s]+\.[^@\s]+", email):
            raise ValueError("invalid email")
        return email


class ForgotPasswordRequest(BaseModel):
    email: str = Field(min_length=3, max_length=254)

    @field_validator("email")
    @classmethod
    def normalize_email(cls, value: str) -> str:
        email = value.strip().lower()
        if not re.fullmatch(r"[^@\s]+@[^@\s]+\.[^@\s]+", email):
            raise ValueError("invalid email")
        return email


class VerifyResetCodeRequest(BaseModel):
    email: str = Field(min_length=3, max_length=254)
    code: str = Field(pattern=r"^[0-9]{8}$")

    @field_validator("email")
    @classmethod
    def normalize_email(cls, value: str) -> str:
        email = value.strip().lower()
        if not re.fullmatch(r"[^@\s]+@[^@\s]+\.[^@\s]+", email):
            raise ValueError("invalid email")
        return email


class ResetPasswordRequest(BaseModel):
    email: str = Field(min_length=3, max_length=254)
    code: str = Field(pattern=r"^[0-9]{8}$")
    new_password: str = Field(min_length=8, max_length=128)

    @field_validator("email")
    @classmethod
    def normalize_email(cls, value: str) -> str:
        email = value.strip().lower()
        if not re.fullmatch(r"[^@\s]+@[^@\s]+\.[^@\s]+", email):
            raise ValueError("invalid email")
        return email

    @field_validator("new_password")
    @classmethod
    def validate_password(cls, value: str) -> str:
        if not (
            len(value) >= 8
            and re.search(r"[A-Z]", value)
            and re.search(r"[a-z]", value)
            and re.search(r"[0-9]", value)
        ):
            raise ValueError("password does not meet security requirements")
        return value


class UserResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    full_name: str
    email: str
    mobile_number: str
    whatsapp_opt_in: bool = False
    country: str
    state: str
    district: str | None
    village_city: str | None
    preferred_language: str
    role: str
    created_at: datetime
    farm_name: str | None = None
    crops_cultivated: str | None = None
    farm_size: float | None = None
    irrigation_method: str | None = None
    farming_experience: int | None = None


class RegisterResponse(UserResponse):
    welcome_email_sent: bool = False
    whatsapp_confirmation_sent: bool = False


class PasswordResetResponse(BaseModel):
    message: str


class FarmerProfileUpdate(BaseModel):
    full_name: str | None = Field(default=None, min_length=1, max_length=120)
    email: str | None = Field(default=None, min_length=3, max_length=254)
    mobile_number: str | None = Field(default=None, min_length=10, max_length=20)
    whatsapp_opt_in: bool = False
    country: str | None = Field(default=None, min_length=1, max_length=80)
    state: str | None = Field(default=None, min_length=1, max_length=100)
    district: str | None = Field(default=None, max_length=100)
    village_city: str | None = Field(default=None, max_length=120)
    preferred_language: Literal["en", "gu", "hi"] | None = None
    farm_name: str | None = Field(default=None, max_length=120)
    crops_cultivated: str | None = Field(default=None, max_length=500)
    farm_size: float | None = Field(default=None, ge=0)
    irrigation_method: str | None = Field(default=None, max_length=100)
    farming_experience: int | None = Field(default=None, ge=0, le=100)

    @field_validator("full_name", "country", "state")
    @classmethod
    def validate_required_profile_text(cls, value: str | None) -> str:
        if value is None or not value.strip():
            raise ValueError("field cannot be empty")
        return value.strip()

    @field_validator(
        "full_name",
        "country",
        "state",
        "district",
        "village_city",
        "farm_name",
        "crops_cultivated",
        "irrigation_method",
    )
    @classmethod
    def normalize_optional_text(cls, value: str | None, info: ValidationInfo) -> str | None:
        if value is None:
            return None
        stripped = value.strip()
        if not stripped and info.field_name in {"full_name", "country", "state"}:
            raise ValueError("field cannot be empty")
        return stripped or None

    @field_validator("mobile_number")
    @classmethod
    def validate_mobile(cls, value: str | None) -> str | None:
        if value is None:
            return None
        mobile = re.sub(r"[\s()-]", "", value)
        if not re.fullmatch(r"\+?[0-9]{10,15}", mobile):
            raise ValueError("invalid mobile number")
        return mobile

    @field_validator("email")
    @classmethod
    def normalize_email(cls, value: str | None) -> str | None:
        if value is None:
            return None
        email = value.strip().lower()
        if not re.fullmatch(r"[^@\s]+@[^@\s]+\.[^@\s]+", email):
            raise ValueError("invalid email")
        return email


class TokenResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    expires_in: int
    user: UserResponse
