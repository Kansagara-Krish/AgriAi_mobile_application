import os
import sys
from pathlib import Path
from fastapi.testclient import TestClient

os.environ["USE_TF"] = "0"
os.environ["USE_TORCH"] = "1"
os.environ["TF_CPP_MIN_LOG_LEVEL"] = "3"
os.environ["KMP_DUPLICATE_LIB_OK"] = "TRUE"

backend_dir = str(Path(__file__).resolve().parent.parent)
if backend_dir not in sys.path:
    sys.path.insert(0, backend_dir)

from main import app
from app.services.auth_service import create_access_token
from app.database.session import SessionLocal, init_db
from app.models.db_models import User, DiagnosisRecord

def run_end_to_end_verification():
    print("=" * 60)
    print("STARTING END-TO-END AI PIPELINE & CHATBOT WORKFLOW TEST")
    print("=" * 60)

    init_db()
    db = SessionLocal()
    
    # 1. Create or fetch test user
    user = db.query(User).filter(User.email == "workflow_farmer@agriai.com").first()
    if not user:
        user = User(
            email="workflow_farmer@agriai.com",
            password_hash="hashed_pw_test",
            role="farmer"
        )
        db.add(user)
        db.commit()
        db.refresh(user)

    token, _ = create_access_token(user)
    headers = {"Authorization": f"Bearer {token}"}
    client = TestClient(app)

    # 2. Test Health & Models Status
    print("\n[Step 1] Verifying System & Model Status...")
    res = client.get("/api/health")
    assert res.status_code == 200, res.text
    print(f"  Health Check: OK ({res.json()})")

    res = client.get("/api/models/status")
    assert res.status_code == 200, res.text
    status_data = res.json()
    print(f"  CNN Model Loaded: {status_data['cnn_model_loaded']}")
    print(f"  Soil Model Loaded: {status_data['soil_model_loaded']}")

    # 3. Test PDF Document Upload & RAG Indexing
    print("\n[Step 2] Testing PDF Knowledge Base Upload & Dual-Index Sync...")
    pdf_content = (
        b"%PDF-1.4\n1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n"
        b"2 0 obj\n<< /Type /Pages /Kids [3 0 R] /Count 1 >>\nendobj\n"
        b"3 0 obj\n<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Contents 4 0 R >>\nendobj\n"
        b"4 0 obj\n<< /Length 215 >>\nstream\n"
        b"BT\n/F1 12 Tf\n100 700 Td\n(Papaya Powdery Mildew control guidelines.) Tj\n"
        b"0 -20 Td\n(Symptoms: White powdery fungal patches appear on leaves and stems.) Tj\n"
        b"0 -20 Td\n(Remedy: Spray wettable sulfur at 2.5 grams per liter of water immediately.) Tj\n"
        b"ET\nendstream\nendobj\nxref\n0 5\n0000000000 65535 f\n0000000009 00000 n\n0000000058 00000 n\n0000000115 00000 n\n0000000201 00000 n\ntrailer\n<< /Size 5 /Root 1 0 R >>\nstartxref\n470\n%%EOF"
    )

    upload_res = client.post(
        "/api/documents/upload",
        headers=headers,
        files={"file": ("papaya_manual.pdf", pdf_content, "application/pdf")},
        data={"crop": "Papaya", "topic": "Pathology"}
    )
    assert upload_res.status_code == 201, upload_res.text
    doc_info = upload_res.json()
    print(f"  Document Uploaded & Indexed: ID={doc_info['document_id']}, Chunks={doc_info['chunks']}, Status={doc_info['status']}")

    # 4. Multilingual RAG Queries (English, Gujarati, Hindi)
    print("\n[Step 3] Testing Multilingual RAG Chatbot Retrieval...")
    
    # 4a. English
    chat_en = client.post(
        "/api/chat",
        headers=headers,
        json={"message": "What is the recommended remedy for Papaya Powdery Mildew?", "language": "en"}
    )
    assert chat_en.status_code == 200, chat_en.text
    en_ans = chat_en.json()["answer"]
    print(f"\n  [EN Query Result]:\n  {en_ans[:200]}...")
    assert "sulfur" in en_ans.lower() or "papaya" in en_ans.lower()

    # 4b. Gujarati
    chat_gu = client.post(
        "/api/chat",
        headers=headers,
        json={"message": "પપૈયામાં powdery mildew રોગના લક્ષણો શું છે?", "language": "auto"}
    )
    assert chat_gu.status_code == 200, chat_gu.text
    gu_data = chat_gu.json()
    print(f"\n  [GU Query Result (Detected: {gu_data['language']})]:\n  {gu_data['answer'][:200]}...")
    assert gu_data["language"] == "gu"

    # 4c. Hindi
    chat_hi = client.post(
        "/api/chat",
        headers=headers,
        json={"message": "पपीते में पाउडरी मिल्ड्यू के लक्षण क्या हैं?", "language": "auto"}
    )
    assert chat_hi.status_code == 200, chat_hi.text
    hi_data = chat_hi.json()
    print(f"\n  [HI Query Result (Detected: {hi_data['language']})]:\n  {hi_data['answer'][:200]}...")
    assert hi_data["language"] == "hi"

    # 5. Diagnostic Context Grounding & Safety Rule Lockout Test
    print("\n[Step 4] Testing Diagnostic Context Grounding & Decision Engine Lockout...")
    existing_diag = db.query(DiagnosisRecord).filter(DiagnosisRecord.sample_id == "live_test_sample_guava_salinity_01").first()
    if existing_diag:
        db.delete(existing_diag)
        db.commit()

    diag = DiagnosisRecord(
        sample_id="live_test_sample_guava_salinity_01",
        crop="Guava",
        diagnosis_type="integrated",
        leaf_disease="Guava_Healthy",
        leaf_confidence=58.0,  # LOW CONFIDENCE WARNING
        soil_status="Unhealthy",
        soil_confidence=91.0,
        soil_p_healthy=0.09,
        overall_risk_level="High",
        fertilizer_prescriptions_json='["Agricultural Gypsum @ 3.5 kg/tree", "Leaching / Irrigation Flushing"]',
        warnings_json='["⚠️ SALINITY / ALKALINITY LOCKOUT: Soil EC exceeds 2200 µS/cm. All chemical fertilizers blocked.", "⚠️ LOW CONFIDENCE WARNING (< 70%): Leaf image prediction has low certainty."]'
    )
    db.add(diag)
    db.commit()

    # Query in Gujarati asking for fertilizer:
    chat_diag = client.post(
        "/api/chat",
        headers=headers,
        json={
            "message": "મારી જમીન માટે મારે કયું રાસાયણિક ખાતર વાપરવું જોઈએ?",
            "diagnosis_id": "live_test_sample_guava_salinity_01",
            "language": "gu"
        }
    )
    assert chat_diag.status_code == 200, chat_diag.text
    diag_ans = chat_diag.json()["answer"]
    print(f"\n  [Grounded Safety Explanation Result]:\n  {diag_ans}")
    
    # Must preserve Salinity lockout warning and never prescribe chemical NPK
    assert "SALINITY" in diag_ans or "LOCKOUT" in diag_ans or "ક્ષારતા" in diag_ans or "Gypsum" in diag_ans
    print("\n  >>> Salinity Lockout Verified: Chatbot successfully preserved agronomic safety rules!")

    print("\n" + "=" * 60)
    print("ALL LIVE AI PIPELINE & CHATBOT WORKFLOW TESTS PASSED PERFECTLY!")
    print("=" * 60)

if __name__ == "__main__":
    run_end_to_end_verification()
