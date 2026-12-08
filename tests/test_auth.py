import sys
from pathlib import Path

import jwt
import pytest
from fastapi import FastAPI
from fastapi.testclient import TestClient
from sqlalchemy import create_engine, inspect, text
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool

backend_path = Path(__file__).resolve().parent.parent / "backend"
if str(backend_path) not in sys.path:
    sys.path.insert(0, str(backend_path))

from app.api.auth_routes import router as auth_router
from app.api.deps import get_db
from app.core.config import settings
from app.database.session import (
    Base,
    migrate_legacy_auth_schema,
    migrate_mobile_number_uniqueness,
)
from app.models.db_models import FarmerProfile, User
from app.services.auth_service import hash_password, verify_password


@pytest.fixture
def auth_client(monkeypatch):
    engine = create_engine(
        "sqlite://",
        connect_args={"check_same_thread": False},
        poolclass=StaticPool,
    )
    Base.metadata.create_all(bind=engine)
    test_session = sessionmaker(autocommit=False, autoflush=False, bind=engine)
    application = FastAPI()
    application.include_router(auth_router, prefix="/api")

    def override_get_db():
        db = test_session()
        try:
            yield db
        finally:
            db.close()

    application.dependency_overrides[get_db] = override_get_db
    monkeypatch.setattr(settings, "AUTH_SECRET_KEY", "test-secret-key-with-at-least-32-bytes")
    with TestClient(application) as client:
        yield client, test_session
    engine.dispose()


def register_payload(**overrides):
    payload = {
        "full_name": "Test Farmer",
        "email": "farmer@example.com",
        "mobile_number": "+919876543210",
        "password": "SecurePass123",
        "state": "Gujarat",
        "district": "Anand",
        "village_city": "Anand",
        "preferred_language": "gu",
    }
    payload.update(overrides)
    return payload


def test_register_hashes_password_and_assigns_farmer_role(auth_client):
    client, session_factory = auth_client
    response = client.post("/api/auth/register", json=register_payload())

    assert response.status_code == 201
    body = response.json()
    assert body["email"] == "farmer@example.com"
    assert body["role"] == "farmer"
    assert body["country"] == "India"
    assert "password_hash" not in body
    with session_factory() as db:
        user = db.query(User).filter_by(email="farmer@example.com").one()
        assert user.password_hash != "SecurePass123"
        assert verify_password("SecurePass123", user.password_hash)
        assert db.get(FarmerProfile, user.id).preferred_language == "gu"


def test_registration_rejects_duplicate_email(auth_client):
    client, _ = auth_client
    assert client.post("/api/auth/register", json=register_payload()).status_code == 201
    duplicate = client.post(
        "/api/auth/register",
        json=register_payload(full_name="Second Farmer", email="FARMER@example.com"),
    )
    assert duplicate.status_code == 409


def test_registration_rejects_malformed_email(auth_client):
    client, _ = auth_client
    response = client.post(
        "/api/auth/register",
        json=register_payload(email="not-an-email"),
    )

    assert response.status_code == 422


def test_registration_rejects_duplicate_mobile_number(auth_client):
    client, _ = auth_client
    first = client.post("/api/auth/register", json=register_payload())
    duplicate = client.post(
        "/api/auth/register",
        json=register_payload(email="another@example.com", mobile_number=" +91 (987) 654-3210 "),
    )

    assert first.status_code == 201
    assert duplicate.status_code == 409
    assert duplicate.json()["detail"] == "mobile_number_already_exists"


def test_profile_update_rejects_mobile_number_used_by_another_farmer(auth_client):
    client, _ = auth_client
    first = client.post("/api/auth/register", json=register_payload())
    second = client.post(
        "/api/auth/register",
        json=register_payload(email="another@example.com", mobile_number="9876543210"),
    )
    assert first.status_code == 201
    assert second.status_code == 201
    token = client.post(
        "/api/auth/login",
        json={"email": "another@example.com", "password": "SecurePass123"},
    ).json()["access_token"]

    response = client.put(
        "/api/auth/profile",
        headers={"Authorization": f"Bearer {token}"},
        json={"mobile_number": "+919876543210"},
    )

    assert response.status_code == 409
    assert response.json()["detail"] == "mobile_number_already_exists"


def test_profile_can_update_registration_contact_details_and_email(auth_client):
    client, _ = auth_client
    client.post("/api/auth/register", json=register_payload())
    token = client.post(
        "/api/auth/login",
        json={"email": "farmer@example.com", "password": "SecurePass123"},
    ).json()["access_token"]

    updated = client.put(
        "/api/auth/profile",
        headers={"Authorization": f"Bearer {token}"},
        json={
            "email": "updated@example.com",
            "mobile_number": "+919876543211",
            "district": "Vadodara",
            "village_city": "Savli",
        },
    )

    assert updated.status_code == 200
    assert updated.json()["email"] == "updated@example.com"
    assert updated.json()["mobile_number"] == "+919876543211"
    assert updated.json()["district"] == "Vadodara"
    assert updated.json()["village_city"] == "Savli"
    assert client.post(
        "/api/auth/login",
        json={"email": "updated@example.com", "password": "SecurePass123"},
    ).status_code == 200


def test_profile_cannot_change_email_to_another_farmer_account(auth_client):
    client, _ = auth_client
    client.post("/api/auth/register", json=register_payload())
    client.post(
        "/api/auth/register",
        json=register_payload(
            full_name="Second Farmer",
            email="second@example.com",
            mobile_number="9876543210",
        ),
    )
    token = client.post(
        "/api/auth/login",
        json={"email": "farmer@example.com", "password": "SecurePass123"},
    ).json()["access_token"]

    response = client.put(
        "/api/auth/profile",
        headers={"Authorization": f"Bearer {token}"},
        json={"email": "second@example.com"},
    )

    assert response.status_code == 409
    assert response.json()["detail"] == "account_already_exists"


def test_registration_rejects_weak_password_and_untrusted_role(auth_client):
    client, _ = auth_client
    response = client.post(
        "/api/auth/register",
        json=register_payload(password="weak", role="admin"),
    )
    assert response.status_code == 422
    assert client.post(
        "/api/auth/register",
        json=register_payload(role="admin"),
    ).json()["role"] == "farmer"


def test_login_current_user_and_logout_revoke_token(auth_client):
    client, _ = auth_client
    client.post("/api/auth/register", json=register_payload())

    login = client.post(
        "/api/auth/login",
        json={"email": "FARMER@example.com", "password": "SecurePass123"},
    )
    assert login.status_code == 200
    token = login.json()["access_token"]
    headers = {"Authorization": f"Bearer {token}"}
    profile = client.get("/api/auth/me", headers=headers)
    assert profile.status_code == 200
    assert profile.json()["email"] == "farmer@example.com"
    assert "password_hash" not in profile.json()

    assert client.post("/api/auth/logout", headers=headers).status_code == 204
    assert client.get("/api/auth/me", headers=headers).status_code == 401


def test_invalid_credentials_and_protected_profile(auth_client):
    client, _ = auth_client
    client.post("/api/auth/register", json=register_payload())
    invalid = client.post(
        "/api/auth/login",
        json={"email": "farmer@example.com", "password": "WrongPass123"},
    )
    assert invalid.status_code == 401
    assert client.get("/api/auth/me").status_code == 401


def test_expired_access_token_is_rejected(auth_client):
    client, _ = auth_client
    client.post("/api/auth/register", json=register_payload())
    token = jwt.encode(
        {"sub": "1", "jti": "expired-token", "exp": 1},
        settings.AUTH_SECRET_KEY,
        algorithm="HS256",
    )
    response = client.get("/api/auth/me", headers={"Authorization": f"Bearer {token}"})
    assert response.status_code == 401


def test_farmer_profile_can_be_completed_after_registration(auth_client):
    client, session_factory = auth_client
    registration = client.post("/api/auth/register", json=register_payload())
    assert registration.status_code == 201
    user_id = registration.json()["id"]
    token = client.post(
        "/api/auth/login",
        json={"email": "farmer@example.com", "password": "SecurePass123"},
    ).json()["access_token"]

    updated = client.put(
        "/api/auth/profile",
        headers={"Authorization": f"Bearer {token}"},
        json={
            "farm_name": "Green Acres",
            "country": "Canada",
            "crops_cultivated": "Guava",
            "farm_size": 2.5,
            "irrigation_method": "Drip",
            "farming_experience": 8,
        },
    )
    assert updated.status_code == 200
    assert updated.json()["farm_name"] == "Green Acres"
    assert updated.json()["country"] == "Canada"
    assert updated.json()["farm_size"] == 2.5
    assert "password_hash" not in updated.json()
    with session_factory() as db:
        profile = db.get(FarmerProfile, user_id)
        assert profile.irrigation_method == "Drip"


def test_password_reset_reports_missing_email_configuration(auth_client, monkeypatch):
    monkeypatch.setattr(settings, "SMTP_HOST", "")
    client, _ = auth_client
    response = client.post(
        "/api/auth/forgot-password",
        json={"email": "farmer@example.com"},
    )
    assert response.status_code == 503
    assert response.json()["detail"] == "email_service_not_configured"


def test_password_hash_does_not_verify_wrong_password():
    password_hash = hash_password("SecurePass123")
    assert verify_password("SecurePass123", password_hash)
    assert not verify_password("OtherPass123", password_hash)


def test_legacy_inline_user_profile_migrates_without_losing_account():
    engine = create_engine(
        "sqlite://",
        connect_args={"check_same_thread": False},
        poolclass=StaticPool,
    )
    try:
        with engine.begin() as connection:
            connection.execute(
                text(
                    """
                    CREATE TABLE users (
                        id INTEGER PRIMARY KEY,
                        full_name VARCHAR(120) NOT NULL,
                        email VARCHAR(254) NOT NULL UNIQUE,
                        mobile_number VARCHAR(20) NOT NULL,
                        password_hash VARCHAR(255) NOT NULL,
                        country VARCHAR(80) NOT NULL,
                        state VARCHAR(100) NOT NULL,
                        district VARCHAR(100),
                        village_city VARCHAR(120),
                        preferred_language VARCHAR(2) NOT NULL,
                        role VARCHAR(20) NOT NULL,
                        created_at DATETIME NOT NULL,
                        is_active BOOLEAN NOT NULL
                    )
                    """
                )
            )
        Base.metadata.create_all(bind=engine)
        with engine.begin() as connection:
            connection.execute(
                text(
                    """
                    INSERT INTO users
                    (id, full_name, email, mobile_number, password_hash, country,
                     state, district, village_city, preferred_language, role,
                     created_at, is_active)
                    VALUES
                    (7, 'Legacy Farmer', 'legacy@example.com', '9999999999',
                     'argon-hash', 'India', 'Gujarat', 'Anand', 'Anand',
                     'gu', 'farmer', '2025-01-01 00:00:00', 1)
                    """
                )
            )

        migrate_legacy_auth_schema(engine)
        columns = {column["name"] for column in inspect(engine).get_columns("users")}
        assert not columns.intersection(
            {"full_name", "mobile_number", "country", "state", "district", "village_city"}
        )
        factory = sessionmaker(bind=engine)
        with factory() as db:
            user = db.query(User).filter_by(email="legacy@example.com").one()
            profile = db.get(FarmerProfile, user.id)
            assert user.id == 7
            assert user.password_hash == "argon-hash"
            assert profile.full_name == "Legacy Farmer"
            assert profile.preferred_language == "gu"
    finally:
        engine.dispose()


def test_existing_farmer_profiles_get_unique_mobile_index():
    engine = create_engine(
        "sqlite://",
        connect_args={"check_same_thread": False},
        poolclass=StaticPool,
    )
    try:
        Base.metadata.create_all(bind=engine)
        with engine.begin() as connection:
            connection.exec_driver_sql("DROP INDEX ix_farmer_profiles_mobile_number")

        migrate_mobile_number_uniqueness(engine)

        with engine.begin() as connection:
            connection.exec_driver_sql(
                """
                INSERT INTO farmer_profiles
                (user_id, full_name, mobile_number, country, state, preferred_language)
                VALUES (1, 'First Farmer', '9876543210', 'India', 'Gujarat', 'en')
                """
            )
            with pytest.raises(IntegrityError, match="UNIQUE constraint failed"):
                connection.exec_driver_sql(
                    """
                    INSERT INTO farmer_profiles
                    (user_id, full_name, mobile_number, country, state, preferred_language)
                    VALUES (2, 'Second Farmer', '9876543210', 'India', 'Gujarat', 'en')
                    """
                )
    finally:
        engine.dispose()
