import os
import pytest
import shutil
import tempfile
from pathlib import Path
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker

os.environ["USE_TF"] = "0"
os.environ["USE_TORCH"] = "1"
os.environ["TF_CPP_MIN_LOG_LEVEL"] = "3"

from app.core.config import settings
from app.models.db_models import (
    Base, User, FarmerProfile, DiagnosisRecord,
    DocumentRecord, ChatConversation, ChatMessage
)
from app.services.auth_service import hash_password, create_access_token
from app.services.vector_store_service import VectorStoreService
from app.services.embedding_service import MultilingualEmbeddingService

if not settings.AUTH_SECRET_KEY:
    settings.AUTH_SECRET_KEY = "test-only-auth-secret-key-for-agriai-tests"

TEST_DB_FILE = "./local_database/test_agriai.db"
TEST_DB_URL = f"sqlite:///{TEST_DB_FILE}"

@pytest.fixture(scope="session")
def test_db_engine():
    Path("./local_database").mkdir(parents=True, exist_ok=True)
    if os.path.exists(TEST_DB_FILE):
        try:
            os.remove(TEST_DB_FILE)
        except Exception:
            pass

    engine = create_engine(TEST_DB_URL, connect_args={"check_same_thread": False})
    Base.metadata.create_all(bind=engine)
    yield engine
    engine.dispose()
    if os.path.exists(TEST_DB_FILE):
        try:
            os.remove(TEST_DB_FILE)
        except Exception:
            pass

@pytest.fixture
def db_session(test_db_engine):
    TestingSessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=test_db_engine)
    session = TestingSessionLocal()
    try:
        yield session
    finally:
        session.rollback()
        session.close()

@pytest.fixture
def test_user(db_session):
    user = db_session.query(User).filter(User.email == "farmer_test@agriai.com").first()
    if not user:
        user = User(
            email="farmer_test@agriai.com",
            password_hash=hash_password("AgriPass123!"),
            role="farmer"
        )
        db_session.add(user)
        db_session.flush()
        profile = FarmerProfile(
            user_id=user.id,
            full_name="Ramesh Patel",
            mobile_number="9876543210",
            country="India",
            state="Gujarat",
            district="Anand",
            preferred_language="gu"
        )
        db_session.add(profile)
        db_session.commit()
        db_session.refresh(user)
    return user

@pytest.fixture
def other_user(db_session):
    user = db_session.query(User).filter(User.email == "other_farmer@agriai.com").first()
    if not user:
        user = User(
            email="other_farmer@agriai.com",
            password_hash=hash_password("OtherPass123!"),
            role="farmer"
        )
        db_session.add(user)
        db_session.flush()
        profile = FarmerProfile(
            user_id=user.id,
            full_name="Suresh Sharma",
            mobile_number="9876500000",
            country="India",
            state="Gujarat",
            preferred_language="hi"
        )
        db_session.add(profile)
        db_session.commit()
        db_session.refresh(user)
    return user

@pytest.fixture
def auth_headers(test_user):
    token, _ = create_access_token(test_user)
    return {"Authorization": f"Bearer {token}"}

@pytest.fixture
def other_auth_headers(other_user):
    token, _ = create_access_token(other_user)
    return {"Authorization": f"Bearer {token}"}

@pytest.fixture
def temp_vector_store():
    temp_dir = Path(tempfile.mkdtemp(prefix="test_vs_"))
    chroma_dir = temp_dir / "chroma"
    faiss_dir = temp_dir / "faiss"
    vs = VectorStoreService(chroma_path=chroma_dir, faiss_path=faiss_dir)
    yield vs
    vs.reset()
    shutil.rmtree(temp_dir, ignore_errors=True)
