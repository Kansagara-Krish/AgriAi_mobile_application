import json
from pathlib import Path

import pytest
from fastapi.testclient import TestClient

from app.api.deps import get_cnn_service, get_diagnosis_repo, get_soil_service
from app.core.config import settings
from app.database.repository import SqliteDiagnosisRepository
from app.database.session import get_db
from app.models.db_models import DiagnosisRecord
from app.api import routes as api_routes
from main import app


@pytest.fixture
def client(db_session):
    def override_get_db():
        yield db_session

    app.dependency_overrides[get_db] = override_get_db
    with TestClient(app) as test_client:
        yield test_client
    app.dependency_overrides.clear()


class FakeCNNService:
    def predict(self, image_path: Path, save_gradcam_dir: Path):
        return {
            "predicted_class": "Guava_Rust",
            "confidence": 94.5,
            "top_3_predictions": [
                {"class": "Guava_Rust", "confidence": 94.5},
                {"class": "Guava_Healthy", "confidence": 4.0},
                {"class": "Guava_Canker", "confidence": 1.5},
            ],
            "gradcam_filename": None,
        }


class FakeSoilService:
    def predict(self, crop, readings):
        return {
            "crop": crop,
            "status": "Unhealthy",
            "confidence": 88.0,
            "p_healthy": 12.0,
            "top_shap_features": [],
        }


def _use_test_diagnosis_repository(db_session, monkeypatch):
    def override_repo():
        return SqliteDiagnosisRepository(db_session)

    app.dependency_overrides[get_diagnosis_repo] = override_repo
    monkeypatch.setattr(
        api_routes,
        "get_diagnosis_repo",
        lambda db: SqliteDiagnosisRepository(db),
    )


def test_leaf_and_soil_results_are_available_in_history(
    client, db_session, monkeypatch, tmp_path
):
    monkeypatch.setattr(settings, "UPLOADS_DIR", tmp_path)
    app.dependency_overrides[get_cnn_service] = FakeCNNService
    app.dependency_overrides[get_soil_service] = FakeSoilService
    _use_test_diagnosis_repository(db_session, monkeypatch)

    leaf_response = client.post(
        "/api/disease/predict",
        files={"image": ("leaf.jpg", b"test-image", "image/jpeg")},
        data={"crop": "Guava"},
    )
    assert leaf_response.status_code == 200

    soil_response = client.post(
        "/api/soil/predict",
        json={"crop": "Guava", "soil_readings": {"pH": 8.6}},
    )
    assert soil_response.status_code == 200

    history_response = client.get("/api/history")
    assert history_response.status_code == 200
    records = history_response.json()["records"]
    records_by_sample_id = {record["sample_id"]: record for record in records}

    leaf_sample_id = leaf_response.json()["sample_id"]
    soil_sample_id = soil_response.json()["sample_id"]

    assert records_by_sample_id[leaf_sample_id]["leaf_disease"] == "Guava_Rust"
    assert records_by_sample_id[soil_sample_id]["soil_status"] == "Unhealthy"


def test_soil_result_reports_failure_when_history_cannot_be_saved(
    client, db_session, monkeypatch
):
    app.dependency_overrides[get_soil_service] = FakeSoilService
    _use_test_diagnosis_repository(db_session, monkeypatch)

    def fail_create(self, data):
        raise RuntimeError("database unavailable")

    monkeypatch.setattr(SqliteDiagnosisRepository, "create", fail_create)

    response = client.post(
        "/api/soil/predict",
        json={"crop": "Guava", "soil_readings": {"pH": 8.6}},
    )

    assert response.status_code == 500
    assert response.json()["detail"] == (
        "Soil diagnosis completed, but could not be saved to history."
    )


def test_history_serialization_handles_legacy_non_finite_prescription_values(
    db_session, monkeypatch
):
    repo = SqliteDiagnosisRepository(db_session)
    created = repo.create({
        "sample_id": "LEGACY-NAN-PRESCRIPTION",
        "crop": "Guava",
        "diagnosis_type": "soil_only",
        "soil_readings": {"pH": float("nan")},
        "fertilizer_prescriptions": [{"advisory": float("nan")}],
    })
    assert created["soil_readings"]["pH"] is None
    assert created["fertilizer_prescriptions"][0]["advisory"] is None

    record = db_session.query(DiagnosisRecord).filter_by(id=created["id"]).one()
    record.fertilizer_prescriptions_json = '[{"advisory": NaN}]'
    db_session.commit()

    history_record = repo.get_by_id(created["id"])
    monkeypatch.setattr(api_routes, "get_diagnosis_repo", lambda _: repo)
    history_response = api_routes.list_history(
        skip=0,
        limit=50,
        crop=None,
        db=db_session,
    )

    assert history_record["fertilizer_prescriptions"][0]["advisory"] is None
    assert history_response["records"][0]["fertilizer_prescriptions"][0]["advisory"] is None
    json.dumps(history_response, allow_nan=False)
