import io
import pytest
from fastapi.testclient import TestClient

from main import app
from app.api.deps import get_embedding_service
from app.database.session import get_db

@pytest.fixture
def client(db_session):
    def override_get_db():
        try:
            yield db_session
        finally:
            pass

    get_embedding_service()
    app.dependency_overrides[get_db] = override_get_db
    with TestClient(app) as test_client:
        yield test_client
    app.dependency_overrides.clear()

def test_chat_invalid_token_and_protected_history_fail(client):
    res_invalid = client.post(
        "/api/chat",
        headers={"Authorization": "Bearer invalid_token"},
        json={"message": "Hello"}
    )
    assert res_invalid.status_code == 401

    res_hist = client.get(
        "/api/chat/history/conv_nonexistent",
        headers={"Authorization": "Bearer invalid_token"},
    )
    assert res_hist.status_code == 401


def test_chat_demo_user_without_token_succeeds(client):
    res = client.post(
        "/api/chat",
        json={"message": "What is powdery mildew?", "language": "en"}
    )
    assert res.status_code == 200
    data = res.json()
    assert "conversation_id" in data
    assert data["language"] == "en"
    assert len(data["answer"]) > 0

def test_chat_authorized_flow(client, auth_headers):
    # Send message
    res = client.post(
        "/api/chat",
        headers=auth_headers,
        json={"message": "What is powdery mildew?", "language": "en"}
    )
    assert res.status_code == 200
    data = res.json()
    assert "conversation_id" in data
    assert data["language"] == "en"
    assert len(data["answer"]) > 0

    conv_id = data["conversation_id"]

    # Retrieve history
    hist_res = client.get(f"/api/chat/history/{conv_id}", headers=auth_headers)
    assert hist_res.status_code == 200
    hist_data = hist_res.json()
    assert hist_data["conversation_id"] == conv_id
    assert len(hist_data["messages"]) == 2  # user + assistant

def test_user_isolation_forbidden(client, auth_headers, other_auth_headers):
    # User A creates a conversation
    res_a = client.post(
        "/api/chat",
        headers=auth_headers,
        json={"message": "User A secret crop question"}
    )
    assert res_a.status_code == 200
    conv_id = res_a.json()["conversation_id"]

    # User B tries to read User A's conversation history
    res_b = client.get(f"/api/chat/history/{conv_id}", headers=other_auth_headers)
    assert res_b.status_code == 403
    assert "forbidden" in res_b.json()["detail"].lower()

    # User B tries to delete User A's conversation
    del_b = client.delete(f"/api/chat/history/{conv_id}", headers=other_auth_headers)
    assert del_b.status_code == 403

    # User A lists, renames, and deletes their own conversation
    list_a = client.get("/api/chat/conversations", headers=auth_headers)
    assert list_a.status_code == 200
    assert any(c["conversation_id"] == conv_id for c in list_a.json()["conversations"])

    ren_a = client.patch(
        f"/api/chat/history/{conv_id}/rename",
        headers=auth_headers,
        json={"title": "Papaya Powdery Mildew Check"},
    )
    assert ren_a.status_code == 200
    assert ren_a.json()["conversation"]["title"] == "Papaya Powdery Mildew Check"

    del_a = client.delete(f"/api/chat/history/{conv_id}", headers=auth_headers)
    assert del_a.status_code == 200

def test_document_upload_and_list_flow(client, auth_headers):
    # Generate a minimal valid PDF payload in memory
    import fitz
    doc = fitz.open()
    page = doc.new_page()
    page.insert_text((50, 72), "Guava rust caused by Puccinia psidii. Spray copper fungicides.")
    pdf_bytes = doc.write()
    doc.close()

    # Upload PDF
    files = {"file": ("guava_manual.pdf", pdf_bytes, "application/pdf")}
    data = {"crop": "Guava", "topic": "Pathology"}
    up_res = client.post("/api/documents/upload", headers=auth_headers, files=files, data=data)
    assert up_res.status_code == 201
    up_data = up_res.json()
    assert up_data["status"] == "completed"
    doc_id = up_data["document_id"]
    assert up_data["chunks"] >= 1

    # List documents
    list_res = client.get("/api/documents", headers=auth_headers)
    assert list_res.status_code == 200
    list_data = list_res.json()
    assert any(d["document_id"] == doc_id for d in list_data["documents"])

    # Get single document
    get_res = client.get(f"/api/documents/{doc_id}", headers=auth_headers)
    assert get_res.status_code == 200
    assert get_res.json()["document_id"] == doc_id

    # Delete document
    del_res = client.delete(f"/api/documents/{doc_id}", headers=auth_headers)
    assert del_res.status_code == 200


def test_rename_history_record_flow(client, db_session):
    from app.database.repository import SqliteDiagnosisRepository
    repo = SqliteDiagnosisRepository(db_session)
    created = repo.create({
        "sample_id": "rename_test_soil_01",
        "crop": "Guava",
        "diagnosis_type": "soil_only",
        "soil_status": "Healthy",
        "soil_confidence": 91.5,
        "overall_risk_level": "Low",
    })
    assert created["custom_name"] is None

    rename_res = client.patch(
        "/api/history/rename_test_soil_01/rename",
        json={"custom_name": "North Plot Guava Soil"},
    )
    assert rename_res.status_code == 200
    body = rename_res.json()
    assert body["status"] == "success"
    assert body["record"]["custom_name"] == "North Plot Guava Soil"

    detail_res = client.get("/api/history/rename_test_soil_01")
    assert detail_res.status_code == 200
    assert detail_res.json()["custom_name"] == "North Plot Guava Soil"
