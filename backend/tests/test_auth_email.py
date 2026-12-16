import datetime
from pathlib import Path

import pytest
from fastapi import HTTPException

from app.api.auth_routes import forgot_password, register, reset_password, verify_reset_code
from app.api.routes import whatsapp_pdf_report
from app.core.config import settings
from app.database.repository import SqliteDiagnosisRepository
from app.models.db_models import (
    FarmerProfile,
    PasswordResetToken,
    User,
)
from app.schemas.auth import (
    ForgotPasswordRequest,
    RegisterRequest,
    ResetPasswordRequest,
    VerifyResetCodeRequest,
)
from app.services.auth_service import (
    create_access_token,
    get_active_user,
    hash_password,
    verify_password,
)
from app.services.email_service import EmailDeliveryError
from app.services.email_service import EmailService
from app.services.whatsapp_service import WhatsAppService


class FakeEmailService:
    is_configured = True

    def __init__(self, *, fail=False):
        self.fail = fail
        self.welcome_messages = []
        self.reset_messages = []
        self.report_messages = []

    def send_welcome_email(self, recipient, farmer_name, pdf_filename=None, pdf_bytes=None):
        if self.fail:
            raise EmailDeliveryError("mail unavailable")
        self.welcome_messages.append((recipient, farmer_name, pdf_filename, pdf_bytes))

    def send_password_reset_code(self, recipient, farmer_name, code):
        if self.fail:
            raise EmailDeliveryError("mail unavailable")
        self.reset_messages.append((recipient, farmer_name, code))

    def send_report_pdf(self, **message):
        if self.fail:
            raise EmailDeliveryError("mail unavailable")
        self.report_messages.append(message)


class FakeWhatsAppService:
    is_configured = True

    def __init__(self):
        self.registration_messages = []
        self.report_messages = []

    def send_registration_confirmation(self, recipient, farmer_name, preferred_language="en"):
        self.registration_messages.append((recipient, farmer_name, preferred_language))

    def send_report_pdf(self, **message):
        self.report_messages.append(message)


def create_farmer(db_session, email="email-test@example.com"):
    user = User(email=email, password_hash=hash_password("OldPass123"))
    db_session.add(user)
    db_session.flush()
    profile = FarmerProfile(
        user_id=user.id,
        full_name="Test Farmer",
        mobile_number=f"98765{user.id:05d}",
        country="India",
        state="Gujarat",
    )
    db_session.add(profile)
    db_session.commit()
    return user, profile


def test_registration_does_not_send_welcome_email(db_session):
    mailer = FakeEmailService()
    response = register(
        RegisterRequest(
            full_name="New Farmer",
            email="new-farmer@example.com",
            mobile_number="9876543210",
            password="SecurePass123",
        ),
        None,
        db_session,
        mailer,
    )

    assert response.welcome_email_sent is False
    assert mailer.welcome_messages == []


def test_registration_succeeds_when_welcome_email_fails(db_session):
    mailer = FakeEmailService(fail=True)
    response = register(
        RegisterRequest(
            full_name="New Farmer",
            email="new-failure@example.com",
            mobile_number="9876543211",
            password="SecurePass123",
        ),
        None,
        db_session,
        mailer,
    )

    assert response.welcome_email_sent is False
    assert db_session.query(User).filter_by(email="new-failure@example.com").first()


def test_password_reset_code_is_generic_one_time_and_revokes_old_tokens(db_session):
    user, _ = create_farmer(db_session)
    old_token, _ = create_access_token(user)
    mailer = FakeEmailService()

    response = forgot_password(
        ForgotPasswordRequest(email=user.email),
        None,
        db_session,
        mailer,
    )

    assert response.message == (
        "If an account exists for that email, a password reset code will be sent."
    )
    assert len(mailer.reset_messages) == 1
    code = mailer.reset_messages[0][2]
    reset = db_session.get(PasswordResetToken, user.id)
    assert reset is not None
    assert code not in reset.code_hash

    with pytest.raises(HTTPException) as error:
        reset_password(
            ResetPasswordRequest(
                email=user.email,
                code="00000000" if code != "00000000" else "00000001",
                new_password="NewSecure123",
            ),
            None,
            db_session,
        )
    assert error.value.status_code == 400
    assert db_session.get(PasswordResetToken, user.id).attempts == 1

    reset_password(
        ResetPasswordRequest(
            email=user.email,
            code=code,
            new_password="NewSecure123",
        ),
        None,
        db_session,
    )

    db_session.refresh(user)
    assert verify_password("NewSecure123", user.password_hash)
    assert user.auth_version == 1
    assert db_session.get(PasswordResetToken, user.id) is None
    with pytest.raises(HTTPException) as error:
        get_active_user(db_session, old_token)
    assert error.value.status_code == 401


def test_forgot_password_does_not_disclose_unknown_email(db_session):
    response = forgot_password(
        ForgotPasswordRequest(email="missing@example.com"),
        None,
        db_session,
        FakeEmailService(),
    )
    assert response.message == (
        "If an account exists for that email, a password reset code will be sent."
    )


def test_whatsapp_report_requires_owner_and_uploads_pdf(db_session, tmp_path, monkeypatch):
    user, profile = create_farmer(db_session, email="report-test@example.com")
    other_user, _ = create_farmer(db_session, email="other-report@example.com")
    report_path = tmp_path / "report_sample-email.pdf"
    report_path.write_bytes(b"%PDF-1.7 test")
    monkeypatch.setattr(settings, "REPORTS_DIR", Path(tmp_path))

    repo = SqliteDiagnosisRepository(db_session)
    report = repo.create(
        {
            "sample_id": "sample-email",
            "crop": "Guava",
            "diagnosis_type": "integrated",
            "report_pdf_filename": report_path.name,
            "user_id": user.id,
        }
    )
    profile.whatsapp_opt_in = True
    db_session.commit()
    whatsapp = FakeWhatsAppService()
    current = (user, {
        "full_name": profile.full_name,
        "mobile_number": profile.mobile_number,
        "whatsapp_opt_in": True,
        "preferred_language": "en",
    })

    with pytest.raises(HTTPException) as error:
        whatsapp_pdf_report(
            "sample-email",
            (other_user, {}),
            db_session,
            None,
            whatsapp,
        )
    assert error.value.status_code == 404
    assert whatsapp.report_messages == []

    result = whatsapp_pdf_report(
        "sample-email",
        current,
        db_session,
        None,
        whatsapp,
    )
    assert result == {"status": "sent"}
    assert whatsapp.report_messages[0]["recipient"] == profile.mobile_number
    assert whatsapp.report_messages[0]["farmer_name"] == profile.full_name
    assert whatsapp.report_messages[0]["pdf_bytes"] == b"%PDF-1.7 test"


def test_password_reset_cooldown_does_not_send_a_second_code(db_session):
    user, _ = create_farmer(db_session, email="cooldown@example.com")
    mailer = FakeEmailService()
    first = forgot_password(
        ForgotPasswordRequest(email=user.email),
        None,
        db_session,
        mailer,
    )
    second = forgot_password(
        ForgotPasswordRequest(email=user.email),
        None,
        db_session,
        mailer,
    )

    assert first.message == second.message
    assert len(mailer.reset_messages) == 1
    reset = db_session.get(PasswordResetToken, user.id)
    assert reset.created_at <= datetime.datetime.now(
        datetime.timezone.utc
    ).replace(tzinfo=None)


def test_smtp_report_message_contains_pdf_attachment(monkeypatch):
    class FakeSMTP:
        message = None

        def __init__(self, *args, **kwargs):
            pass

        def __enter__(self):
            return self

        def __exit__(self, *args):
            return False

        def starttls(self, **kwargs):
            pass

        def login(self, username, password):
            pass

        def send_message(self, message):
            self.message = message
            FakeSMTP.message = message
            return {}

    monkeypatch.setattr(settings, "SMTP_HOST", "smtp.example.com")
    monkeypatch.setattr(settings, "SMTP_PORT", 587)
    monkeypatch.setattr(settings, "SMTP_SENDER", "agriai@example.com")
    monkeypatch.setattr(settings, "SMTP_USERNAME", "")
    monkeypatch.setattr(settings, "SMTP_PASSWORD", "")
    monkeypatch.setattr(settings, "SMTP_STARTTLS", True)
    monkeypatch.setattr(settings, "SMTP_USE_SSL", False)
    monkeypatch.setattr("app.services.email_service.smtplib.SMTP", FakeSMTP)

    EmailService().send_report_pdf(
        recipient="farmer@example.com",
        farmer_name="Test Farmer",
        sample_id="sample-1",
        crop="Guava",
        pdf_filename="report_sample-1.pdf",
        pdf_bytes=b"%PDF-1.7 test",
    )

    assert FakeSMTP.message["To"] == "farmer@example.com"
    attachment = list(FakeSMTP.message.iter_attachments())[0]
    assert attachment.get_content_type() == "application/pdf"
    assert attachment.get_filename() == "report_sample-1.pdf"
    assert attachment.get_content() == b"%PDF-1.7 test"


def test_verify_reset_code_validates_before_password_reset(db_session):
    user, _ = create_farmer(db_session, email="verify-step@example.com")
    mailer = FakeEmailService()

    forgot_password(
        ForgotPasswordRequest(email=user.email),
        None,
        db_session,
        mailer,
    )
    code = mailer.reset_messages[0][2]

    with pytest.raises(HTTPException) as error:
        verify_reset_code(
            VerifyResetCodeRequest(
                email=user.email,
                code="00000000" if code != "00000000" else "00000001",
            ),
            None,
            db_session,
        )
    assert error.value.status_code == 400
    assert db_session.get(PasswordResetToken, user.id).attempts == 1

    verify_resp = verify_reset_code(
        VerifyResetCodeRequest(email=user.email, code=code),
        None,
        db_session,
    )
    assert verify_resp.message == "reset_code_verified"
    assert db_session.get(PasswordResetToken, user.id) is not None

    reset_password(
        ResetPasswordRequest(
            email=user.email,
            code=code,
            new_password="NewSecure123",
        ),
        None,
        db_session,
    )
    db_session.refresh(user)
    assert verify_password("NewSecure123", user.password_hash)
    assert db_session.get(PasswordResetToken, user.id) is None


def test_whatsapp_report_generates_pdf_with_real_captured_image(
    db_session, tmp_path, monkeypatch
):
    from io import BytesIO
    from PIL import Image
    from app.services.report_service import ReportService

    uploads_dir = tmp_path / "uploads"
    reports_dir = tmp_path / "reports"
    uploads_dir.mkdir()
    reports_dir.mkdir()
    monkeypatch.setattr(settings, "UPLOADS_DIR", uploads_dir)
    monkeypatch.setattr(settings, "REPORTS_DIR", reports_dir)

    img_path = uploads_dir / "captured_leaf.jpg"
    buf = BytesIO()
    Image.new("RGB", (64, 64), color=(34, 139, 34)).save(buf, format="JPEG")
    img_bytes = buf.getvalue()
    img_path.write_bytes(img_bytes)

    user, profile = create_farmer(db_session, email="leaf-report@example.com")
    profile.whatsapp_opt_in = True
    db_session.commit()
    repo = SqliteDiagnosisRepository(db_session)
    repo.create(
        {
            "sample_id": "SMP-LEAF123",
            "crop": "Guava",
            "diagnosis_type": "leaf_only",
            "image_filename": "captured_leaf.jpg",
            "leaf_disease": "Guava_Rust",
            "leaf_confidence": 96.4,
            "top_3_predictions": [
                {"crop_class": "Guava_Rust", "confidence": 96.4},
                {"crop_class": "Guava_Healthy", "confidence": 2.6},
                {"crop_class": "Guava_Canker", "confidence": 1.0},
            ],
            "overall_risk_level": "High",
            "agronomic_summary": "Leaf vision diagnosis: Guava_Rust with 96.4% confidence.",
            "report_pdf_filename": "report_SMP-LEAF123.pdf",
            "user_id": user.id,
        }
    )

    whatsapp = FakeWhatsAppService()
    result = whatsapp_pdf_report(
        "SMP-LEAF123",
        (user, {
            "full_name": profile.full_name,
            "mobile_number": profile.mobile_number,
            "whatsapp_opt_in": True,
            "preferred_language": "en",
        }),
        db_session,
        ReportService(),
        whatsapp,
    )
    assert result == {"status": "sent"}
    assert len(whatsapp.report_messages) == 1
    sent = whatsapp.report_messages[0]
    assert sent["recipient"] == profile.mobile_number
    assert sent["pdf_filename"] == "report_SMP-LEAF123.pdf"
    assert sent["pdf_bytes"].startswith(b"%PDF-")
    assert sent["sample_id"] == "SMP-LEAF123"


def test_end_to_end_auth_reset_predict_and_whatsapp_workflow(
    db_session, tmp_path, monkeypatch
):
    from io import BytesIO
    from PIL import Image
    from fastapi.testclient import TestClient
    from main import app
    from app.api.deps import (
        get_cnn_service,
        get_diagnosis_repo,
        get_email_service,
        get_mongo_auth,
        get_whatsapp_service,
    )
    from app.api import routes as api_routes
    from app.database.session import get_db

    uploads_dir = tmp_path / "uploads"
    reports_dir = tmp_path / "reports"
    uploads_dir.mkdir()
    reports_dir.mkdir()
    monkeypatch.setattr(settings, "UPLOADS_DIR", uploads_dir)
    monkeypatch.setattr(settings, "REPORTS_DIR", reports_dir)

    mailer = FakeEmailService()
    whatsapp = FakeWhatsAppService()

    class StubCNN:
        is_loaded = True

        def predict(self, image_path: Path, save_gradcam_dir: Path):
            return {
                "predicted_class": "Guava_Rust",
                "confidence": 95.2,
                "top_3_predictions": [
                    {"class": "Guava_Rust", "confidence": 95.2},
                    {"class": "Guava_Healthy", "confidence": 3.8},
                    {"class": "Guava_Canker", "confidence": 1.0},
                ],
                "gradcam_filename": None,
            }

    def override_get_db():
        yield db_session

    app.dependency_overrides[get_db] = override_get_db
    app.dependency_overrides[get_mongo_auth] = lambda: None
    app.dependency_overrides[get_email_service] = lambda: mailer
    app.dependency_overrides[get_whatsapp_service] = lambda: whatsapp
    app.dependency_overrides[get_cnn_service] = StubCNN
    app.dependency_overrides[get_diagnosis_repo] = lambda: SqliteDiagnosisRepository(db_session)
    monkeypatch.setattr(api_routes, "get_diagnosis_repo", lambda db: SqliteDiagnosisRepository(db))

    try:
        with TestClient(app) as client:
            reg = client.post(
                "/api/auth/register",
                json={
                    "full_name": "Workflow Farmer",
                    "email": "workflow@example.com",
                    "mobile_number": "9876500001",
                    "password": "OldPassword1",
                    "whatsapp_opt_in": True,
                },
            )
            assert reg.status_code == 201
            assert reg.json()["welcome_email_sent"] is False
            assert reg.json()["whatsapp_confirmation_sent"] is True
            assert mailer.welcome_messages == []
            assert len(whatsapp.registration_messages) == 1

            forgot = client.post(
                "/api/auth/forgot-password",
                json={"email": "workflow@example.com"},
            )
            assert forgot.status_code == 200
            assert len(mailer.reset_messages) == 1
            code = mailer.reset_messages[0][2]

            verify = client.post(
                "/api/auth/verify-reset-code",
                json={"email": "workflow@example.com", "code": code},
            )
            assert verify.status_code == 200
            assert verify.json()["message"] == "reset_code_verified"

            reset = client.post(
                "/api/auth/reset-password",
                json={
                    "email": "workflow@example.com",
                    "code": code,
                    "new_password": "NewPassword1",
                },
            )
            assert reset.status_code == 200

            login = client.post(
                "/api/auth/login",
                json={"email": "workflow@example.com", "password": "NewPassword1"},
            )
            assert login.status_code == 200
            token = login.json()["access_token"]
            headers = {"Authorization": f"Bearer {token}"}

            img_buf = BytesIO()
            Image.new("RGB", (64, 64), color=(0, 128, 0)).save(img_buf, format="JPEG")
            raw_img = img_buf.getvalue()

            predict = client.post(
                "/api/disease/predict",
                headers=headers,
                files={"image": ("real_leaf.jpg", raw_img, "image/jpeg")},
                data={"crop": "Guava"},
            )
            assert predict.status_code == 200
            sample_id = predict.json()["sample_id"]
            assert predict.json()["predicted_class"] == "Guava_Rust"

            sent_report = client.post(f"/api/reports/{sample_id}/whatsapp", headers=headers)
            assert sent_report.status_code == 200
            assert sent_report.json() == {"status": "sent"}
            assert len(whatsapp.report_messages) == 1
            sent = whatsapp.report_messages[0]
            assert sent["recipient"] == "9876500001"
            assert sent["sample_id"] == sample_id
            assert sent["pdf_bytes"].startswith(b"%PDF-")
    finally:
        app.dependency_overrides.clear()
