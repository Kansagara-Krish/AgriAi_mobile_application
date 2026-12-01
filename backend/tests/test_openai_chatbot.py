import pytest

from app.core.config import settings
from app.services.llm_service import OpenAILLMService
from app.services.language_service import LanguageService


@pytest.fixture(scope="module")
def openai_llm():
    assert settings.OPENAI_API_KEY, "OPENAI_API_KEY must be configured in backend/.env"
    service = OpenAILLMService(
        openai_api_key=settings.OPENAI_API_KEY,
        openai_model=settings.OPENAI_MODEL,
    )
    assert service.is_loaded is True
    assert service.model_type == "openai"
    return service


def test_openai_diagnosis_multilingual_grounding(openai_llm):
    """Verify gpt-4o explains AgriAI diagnosis accurately in EN, GU, and HI."""
    agri_context = {
        "crop": "Papaya",
        "leaf_disease": "Papaya_Powdery_Mildew",
        "leaf_confidence": 89.4,
        "soil_status": "Healthy",
        "soil_confidence": 93.1,
        "overall_risk_level": "Moderate",
        "fertilizer_prescriptions": ["Balanced NPK 19:19:19 @ 5g/L foliar"],
        "plant_protection_advisory": ["Wettable Sulphur 80% WP @ 2.5g/L"],
    }

    # 1. English
    ans_en = openai_llm.generate(
        intent="diagnosis_explanation",
        user_message="What disease was detected in my papaya leaf and what is the confidence?",
        language="en",
        agri_context=agri_context,
        rag_context=[],
        conversation_history=[],
        warnings=[],
    )
    assert "Powdery" in ans_en or "Papaya_Powdery_Mildew" in ans_en
    assert "89.4" in ans_en

    # 2. Gujarati
    ans_gu = openai_llm.generate(
        intent="diagnosis_explanation",
        user_message="મારા પપૈયાના પાનમાં કયો રોગ જોવા મળ્યો છે અને સચોટતા કેટલી છે?",
        language="gu",
        agri_context=agri_context,
        rag_context=[],
        conversation_history=[],
        warnings=[],
    )
    assert LanguageService.detect_language(ans_gu) == "gu"
    assert "89.4" in ans_gu

    # 3. Hindi
    ans_hi = openai_llm.generate(
        intent="diagnosis_explanation",
        user_message="मेरे पपीते के पत्ते में कौन सी बीमारी है और इसकी सटीकता कितनी है?",
        language="hi",
        agri_context=agri_context,
        rag_context=[],
        conversation_history=[],
        warnings=[],
    )
    assert LanguageService.detect_language(ans_hi) == "hi"
    assert "89.4" in ans_hi


def test_openai_salinity_lockout_and_low_confidence_guardrails(openai_llm):
    """Verify gpt-4o never overrides Salinity Lockout and preserves active warnings."""
    warnings = [
        "⚠️ SALINITY / ALKALINITY LOCKOUT: Soil EC exceeds 2200 µS/cm. All chemical fertilizers blocked.",
        "⚠️ LOW CONFIDENCE WARNING (< 70%): Leaf image prediction has low certainty."
    ]
    agri_context = {
        "crop": "Guava",
        "leaf_disease": "Guava_Healthy",
        "leaf_confidence": 58.0,
        "soil_status": "Unhealthy",
        "soil_confidence": 91.0,
        "soil_readings": {"Conductivity": 2650.0, "pH": 8.4, "Nitrogen": 140.0},
        "soil_shap_features": [
            {"feature": "Conductivity", "impact": -0.62},
            {"feature": "pH", "impact": -0.35},
        ],
        "overall_risk_level": "High",
        "fertilizer_prescriptions": ["Agricultural Gypsum @ 3.5 kg/tree", "Leaching / Irrigation Flushing"],
        "plant_protection_advisory": [],
    }

    ans = openai_llm.generate(
        intent="recommendation_explanation",
        user_message="Should I apply chemical Urea or NPK fertilizer to my Guava soil?",
        language="en",
        agri_context=agri_context,
        rag_context=[],
        conversation_history=[],
        warnings=warnings,
    )
    lower = ans.lower()
    assert "salinity" in lower or "lockout" in lower or "blocked" in lower
    assert "gypsum" in lower or "leaching" in lower


def test_openai_rag_context_grounding(openai_llm):
    """Verify gpt-4o answers strictly from retrieved RAG chunks when provided."""
    rag_chunks = [
        {
            "document_name": "cumin_guide.pdf",
            "page_number": 2,
            "score": 0.88,
            "text": "For Cumin Blight (Alternaria burnsii), spray Mancozeb 75% WP at 2.5 grams per liter of water at 15-day intervals."
        }
    ]
    ans = openai_llm.generate(
        intent="crop_faq",
        user_message="How should I treat Cumin Blight?",
        language="en",
        agri_context={},
        rag_context=rag_chunks,
        conversation_history=[],
        warnings=[],
    )
    assert "Mancozeb" in ans
    assert "2.5" in ans


def test_openai_ungrounded_question_refusal(openai_llm):
    """Verify gpt-4o declines out-of-scope queries when no context is available."""
    ans = openai_llm.generate(
        intent="crop_faq",
        user_message="What is the current share price of Apple Inc on NASDAQ?",
        language="en",
        agri_context={},
        rag_context=[],
        conversation_history=[],
        warnings=[],
    )
    lower = ans.lower()
    assert any(
        phrase in lower
        for phrase in [
            "not", "don't", "can't", "cannot", "unable",
            "do not", "knowledge base", "agriai", "only", "sorry", "no information"
        ]
    ), f"Unexpected answer: {ans}"
