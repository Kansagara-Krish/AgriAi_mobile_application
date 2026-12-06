import pytest

from app.services.language_service import LanguageService
from app.services.chat_service import ChatOrchestrationService
from app.services.vector_store_service import VectorStoreService
from app.services.embedding_service import MultilingualEmbeddingService
from app.services.llm_service import LocalLLMService
from app.database.repository import SqliteDiagnosisRepository

@pytest.fixture
def chat_service(temp_vector_store):
    emb = MultilingualEmbeddingService()
    llm = LocalLLMService(openai_api_key="")
    return ChatOrchestrationService(
        vector_store=temp_vector_store,
        embedding_service=emb,
        llm_service=llm
    )

def test_language_detection_deterministic():
    # English
    assert LanguageService.detect_language("What disease was detected in my papaya leaf?") == "en"
    assert LanguageService.detect_language("What does my soil result mean?") == "en"

    # Hindi
    assert LanguageService.detect_language("मेरे पपीते के पत्ते में कौन सी बीमारी पाई गई है?") == "hi"
    assert LanguageService.detect_language("मेरी मिट्टी की रिपोर्ट का क्या मतलब है?") == "hi"

    # Gujarati
    assert LanguageService.detect_language("મારા પપૈયાના પાનમાં કયો રોગ જોવા મળ્યો છે?") == "gu"
    assert LanguageService.detect_language("મારા માટીના રિપોર્ટનો અર્થ શું છે?") == "gu"

    # Mixed with English technical terms
    assert LanguageService.detect_language("પપૈયામાં powdery mildew ના લક્ષણો શું છે?") == "gu"
    assert LanguageService.detect_language("पपीते में powdery mildew के लक्षण क्या हैं?") == "hi"

def test_multilingual_benchmark_queries(chat_service, test_user, db_session):
    # Seed a diagnosis record
    repo = SqliteDiagnosisRepository(db_session)
    diag = repo.create({
        "sample_id": "test_sample_papaya_01",
        "crop": "Papaya",
        "diagnosis_type": "integrated",
        "leaf_disease": "Papaya_Powdery_Mildew",
        "leaf_confidence": 88.5,
        "soil_status": "Healthy",
        "soil_confidence": 92.0,
        "soil_p_healthy": 0.92,
        "overall_risk_level": "Moderate",
        "warnings": ["ℹ️ UNVERIFIED SAMPLE PAIRING: Leaf image and soil test may originate from different plots."]
    })

    # Case 1: English Disease query
    res_en = chat_service.process_chat(
        user_message="What disease was detected in my papaya leaf?",
        user=test_user,
        db=db_session,
        diagnosis_id=diag["sample_id"],
        language="auto"
    )
    assert res_en["language"] == "en"
    assert "Papaya" in res_en["answer"]
    assert "Papaya_Powdery_Mildew" in res_en["answer"]

    # Case 2: Hindi Disease query
    res_hi = chat_service.process_chat(
        user_message="मेरे पपीते के पत्ते में कौन सी बीमारी पाई गई है?",
        user=test_user,
        db=db_session,
        diagnosis_id=diag["sample_id"],
        language="auto"
    )
    assert res_hi["language"] == "hi"
    assert "Papaya" in res_hi["answer"]
    assert "Papaya_Powdery_Mildew" in res_hi["answer"]
    assert LanguageService.detect_language(res_hi["answer"]) == "hi"

    # Case 3: Gujarati Disease query
    res_gu = chat_service.process_chat(
        user_message="મારા પપૈયાના પાનમાં કયો રોગ જોવા મળ્યો છે?",
        user=test_user,
        db=db_session,
        diagnosis_id=diag["sample_id"],
        language="auto"
    )
    assert res_gu["language"] == "gu"
    assert "Papaya" in res_gu["answer"]
    assert "Papaya_Powdery_Mildew" in res_gu["answer"]
    assert LanguageService.detect_language(res_gu["answer"]) == "gu"

    # Case 4: English Soil query
    res_soil_en = chat_service.process_chat(
        user_message="What does my soil result mean?",
        user=test_user,
        db=db_session,
        diagnosis_id=diag["sample_id"],
        language="auto"
    )
    assert res_soil_en["language"] == "en"
    assert "Healthy" in res_soil_en["answer"]

    # Case 5: Hindi Soil query
    res_soil_hi = chat_service.process_chat(
        user_message="मेरी मिट्टी की रिपोर्ट का क्या मतलब है?",
        user=test_user,
        db=db_session,
        diagnosis_id=diag["sample_id"],
        language="auto"
    )
    assert res_soil_hi["language"] == "hi"
    assert "Healthy" in res_soil_hi["answer"]
    assert LanguageService.detect_language(res_soil_hi["answer"]) == "hi"

    # Case 6: Gujarati Soil query
    res_soil_gu = chat_service.process_chat(
        user_message="મારા માટીના રિપોર્ટનો અર્થ શું છે?",
        user=test_user,
        db=db_session,
        diagnosis_id=diag["sample_id"],
        language="auto"
    )
    assert res_soil_gu["language"] == "gu"
    assert "Healthy" in res_soil_gu["answer"]
    assert LanguageService.detect_language(res_soil_gu["answer"]) == "gu"
