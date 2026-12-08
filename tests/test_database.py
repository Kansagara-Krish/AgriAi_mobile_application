import sys
import uuid
from types import SimpleNamespace
from pathlib import Path
import pytest
from fastapi import HTTPException
from sqlalchemy import create_engine, inspect, text
from sqlalchemy.orm import sessionmaker

backend_path = Path(__file__).resolve().parent.parent / "backend"
if str(backend_path) not in sys.path:
    sys.path.insert(0, str(backend_path))

from app.models.db_models import Base
from app.database.repository import SqliteDiagnosisRepository
from app.core.config import settings
from app.database.session import migrate_diagnosis_schema
from app.services.report_service import ReportService
from app.api import routes as api_routes


@pytest.fixture
def db_session():
    """In-memory SQLite session for isolated database tests."""
    engine = create_engine("sqlite:///:memory:", connect_args={"check_same_thread": False})
    Base.metadata.create_all(bind=engine)
    TestingSessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)
    session = TestingSessionLocal()
    try:
        yield session
    finally:
        session.close()


def test_repository_crud(db_session):
    repo = SqliteDiagnosisRepository(db_session)
    sample_id = f"TEST-{uuid.uuid4().hex[:6]}"

    # 1. Create
    data = {
        "sample_id": sample_id,
        "crop": "Guava",
        "diagnosis_type": "integrated",
        "is_paired_sample": True,
        "leaf_disease": "Guava_Canker",
        "leaf_confidence": 94.5,
        "soil_status": "Healthy",
        "soil_confidence": 88.0,
        "overall_risk_level": "Moderate",
        "agronomic_summary": "Test summary narrative.",
        "warnings": ["Test warning alert"]
    }
    created = repo.create(data)
    assert created["id"] is not None
    assert created["sample_id"] == sample_id
    rec_id = created["id"]

    # 2. Get by ID
    fetched_by_id = repo.get_by_id(rec_id)
    assert fetched_by_id is not None
    assert fetched_by_id["leaf_disease"] == "Guava_Canker"

    # 3. Get by sample_id
    fetched_by_sample = repo.get_by_sample_id(sample_id)
    assert fetched_by_sample is not None
    assert fetched_by_sample["id"] == rec_id

    # 4. List all
    all_records = repo.list_all(skip=0, limit=10)
    assert len(all_records) >= 1

    guava_records = repo.list_all(crop="Guava")
    assert len(guava_records) >= 1

    papaya_records = repo.list_all(crop="Papaya")
    assert len(papaya_records) == 0

    # 5. Delete
    deleted = repo.delete(rec_id)
    assert deleted is True

    # Confirm deletion
    assert repo.get_by_id(rec_id) is None


def test_my_reports_are_filtered_by_owner_and_keep_farmer_snapshot(db_session):
    repo = SqliteDiagnosisRepository(db_session)
    owner_report = repo.create({
        "sample_id": "OWNER-REPORT-1",
        "crop": "Guava",
        "diagnosis_type": "integrated",
        "report_pdf_filename": "owner-report.pdf",
        "user_id": 41,
        "farmer_details": {"district": "Anand"},
    })
    repo.create({
        "sample_id": "OTHER-REPORT-1",
        "crop": "Papaya",
        "diagnosis_type": "integrated",
        "report_pdf_filename": "other-report.pdf",
        "user_id": 42,
    })
    repo.create({
        "sample_id": "OWNER-NO-PDF",
        "crop": "Guava",
        "diagnosis_type": "integrated",
        "user_id": 41,
    })

    reports = repo.list_reports_for_user(41)
    public_record = repo.get_by_id(owner_report["id"])
    report_record = repo.get_report_by_id(owner_report["id"])

    assert [report["id"] for report in reports] == [owner_report["id"]]
    assert "user_id" not in public_record
    assert "farmer_details" not in public_record
    assert report_record["user_id"] == 41
    assert report_record["farmer_details"] == {"district": "Anand"}


def test_pdf_report_includes_farmer_location_snapshot(tmp_path, monkeypatch):
    import fitz

    monkeypatch.setattr(settings, "REPORTS_DIR", tmp_path)
    report_path = ReportService().generate_pdf_report({
        "sample_id": "PROFILE-REPORT",
        "crop": "Guava",
        "diagnosis_type": "soil_only",
        "farmer_details": {
            "full_name": "Test Farmer",
            "district": "Anand",
            "state": "Gujarat",
        },
    })

    with fitz.open(report_path) as document:
        report_text = "\n".join(page.get_text() for page in document)
    assert "Test Farmer" in report_text
    assert "Anand" in report_text


def test_diagnosis_schema_migration_adds_report_ownership_fields():
    engine = create_engine("sqlite://")
    with engine.begin() as connection:
        connection.execute(text(
            "CREATE TABLE diagnosis_records "
            "(id INTEGER PRIMARY KEY, is_viewed BOOLEAN, custom_name VARCHAR(120))"
        ))

    migrate_diagnosis_schema(engine)

    columns = {column["name"] for column in inspect(engine).get_columns("diagnosis_records")}
    indexes = {index["name"] for index in inspect(engine).get_indexes("diagnosis_records")}
    assert {"user_id", "farmer_details_json"}.issubset(columns)
    assert "ix_diagnosis_records_user_id" in indexes
    engine.dispose()


def test_my_reports_endpoint_and_download_enforce_owner(db_session, monkeypatch):
    repo = SqliteDiagnosisRepository(db_session)
    owner_record = repo.create({
        "sample_id": "PRIVATE-REPORT",
        "crop": "Guava",
        "diagnosis_type": "soil_only",
        "report_pdf_filename": "private-report.pdf",
        "user_id": 41,
        "farmer_details": {"district": "Anand"},
    })
    repo.create({
        "sample_id": "OTHER-PRIVATE-REPORT",
        "crop": "Papaya",
        "diagnosis_type": "leaf_only",
        "report_pdf_filename": "other-private-report.pdf",
        "user_id": 42,
    })
    monkeypatch.setattr(api_routes, "get_diagnosis_repo", lambda _: repo)

    response = api_routes.list_my_reports((SimpleNamespace(id=41), {}), db_session)

    assert [record["id"] for record in response["records"]] == [owner_record["id"]]
    with pytest.raises(HTTPException) as error:
        api_routes.download_pdf_report(
            str(owner_record["id"]),
            current=(SimpleNamespace(id=42), {}),
            db=db_session,
            report_svc=None,
        )
    assert error.value.status_code == 404
