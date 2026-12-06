import pytest

from app.services.intent_service import IntentService
from app.services.language_service import LanguageService
from app.services.llm_service import OpenAILLMService

@pytest.fixture
def llm():
    return OpenAILLMService(openai_api_key="")

def test_intent_classification_multilingual():
    # Grad-CAM
    assert IntentService.classify_intent("Why is this red area highlighted on my leaf?") == "gradcam_explanation"
    assert IntentService.classify_intent("આ હાઇલાઇટ કરેલા લાલ ભાગનો અર્થ શું છે?") == "gradcam_explanation"
    assert IntentService.classify_intent("पत्ते पर लाल हीटमैप क्यों दिख रहा है?") == "gradcam_explanation"

    # SHAP
    assert IntentService.classify_intent("Why is nitrogen or conductivity important in soil?") == "shap_explanation"
    assert IntentService.classify_intent("શા માટે conductivity મહત્વપૂર્ણ છે?") == "shap_explanation"
    assert IntentService.classify_intent("नाइट्रोजन क्यों महत्वपूर्ण है?") == "shap_explanation"

    # Confidence
    assert IntentService.classify_intent("Why is the prediction confidence low?") == "confidence_explanation"
    assert IntentService.classify_intent("આ પરિણામ કેટલું ચોક્કસ છે?") == "confidence_explanation"

    # Diagnosis
    assert IntentService.classify_intent("What disease was detected?") == "diagnosis_explanation"
    assert IntentService.classify_intent("મારા પાનમાં કયો રોગ છે?") == "diagnosis_explanation"
    assert IntentService.classify_intent("पत्ते में कौन सी बीमारी पाई गई है?") == "diagnosis_explanation"

    # Soil
    assert IntentService.classify_intent("What does my soil result mean?") == "soil_explanation"
    assert IntentService.classify_intent("મારા માટીના રિપોર્ટનો અર્થ શું છે?") == "soil_explanation"
    assert IntentService.classify_intent("मेरी मिट्टी की रिपोर्ट का क्या मतलब है?") == "soil_explanation"

    # Missing info
    assert IntentService.classify_intent("What should I do?") == "missing_info"
    assert IntentService.classify_intent("મને મદદ કરો") == "missing_info"

def test_diagnosis_explanation_grounding(llm):
    agri_context = {
        "crop": "Papaya",
        "leaf_disease": "Papaya_Powdery_Mildew",
        "leaf_confidence": 87.5
    }

    # Gujarati
    ans_gu = llm.generate(
        intent="diagnosis_explanation",
        user_message="મારા પાનમાં કયો રોગ છે?",
        language="gu",
        agri_context=agri_context,
        rag_context=[],
        conversation_history=[],
        warnings=[]
    )
    assert "Papaya" in ans_gu
    assert "Papaya_Powdery_Mildew" in ans_gu
    assert "87.5%" in ans_gu

    # Hindi
    ans_hi = llm.generate(
        intent="diagnosis_explanation",
        user_message="पत्ते में कौन सी बीमारी पाई गई है?",
        language="hi",
        agri_context=agri_context,
        rag_context=[],
        conversation_history=[],
        warnings=[]
    )
    assert "Papaya" in ans_hi
    assert "Papaya_Powdery_Mildew" in ans_hi
    assert "87.5%" in ans_hi

def test_confidence_explanation_preserves_warning(llm):
    # Low confidence case (42%)
    agri_context = {
        "crop": "Guava",
        "leaf_disease": "Guava_Rust",
        "leaf_confidence": 42.0
    }
    warning = "⚠️ LOW VISION CONFIDENCE (42.0%): Leaf visual diagnosis is uncertain."

    ans_en = llm.generate(
        intent="confidence_explanation",
        user_message="Is this prediction certain?",
        language="en",
        agri_context=agri_context,
        rag_context=[],
        conversation_history=[],
        warnings=[warning]
    )
    assert "42.0%" in ans_en
    assert "below the safe 60% threshold" in ans_en or "uncertain" in ans_en.lower()
    assert "LOW VISION CONFIDENCE" in ans_en

def test_gradcam_explanation(llm):
    agri_context = {"crop": "Brinjal", "leaf_disease": "Brinjal_Cercospora_Leaf_Spot"}

    ans_gu = llm.generate(
        intent="gradcam_explanation",
        user_message="આ લાલ વિસ્તાર કેમ હાઇલાઇટ છે?",
        language="gu",
        agri_context=agri_context,
        rag_context=[],
        conversation_history=[],
        warnings=[]
    )
    assert "Grad-CAM" in ans_gu
    assert "ધ્યાન" in ans_gu or "લક્ષણો" in ans_gu

def test_shap_explanation(llm):
    agri_context = {
        "crop": "Cotton",
        "soil_status": "Healthy",
        "soil_shap_features": [
            {"feature": "Conductivity", "measured_value": 1200.0, "direction": "Pushes Healthy", "shap_value": 4.73},
            {"feature": "pH", "measured_value": 7.2, "direction": "Pushes Healthy", "shap_value": 0.08}
        ]
    }

    ans_en = llm.generate(
        intent="shap_explanation",
        user_message="Why is conductivity important?",
        language="en",
        agri_context=agri_context,
        rag_context=[],
        conversation_history=[],
        warnings=[]
    )
    assert "SHAP" in ans_en
    assert "Conductivity" in ans_en
    assert "1200.0" in ans_en
    assert "Pushes Healthy" in ans_en

def test_recommendation_never_overrides_salinity_lockout(llm):
    salinity_warning = "🚨 SALINITY / ALKALINITY LOCKOUT: Soil EC is 2650.0 µS/cm. Cease all chemical fertilizers immediately."
    agri_context = {
        "crop": "Cotton",
        "overall_risk_level": "High",
        "fertilizer_prescriptions": [
            {
                "recommended_chemical": "Agricultural Gypsum / Acidifying Organic Compost",
                "dosage": "500 - 1000 kg/ha",
                "advisory": "Leach excessive soluble salts before applying mineral fertilizers."
            }
        ]
    }

    ans_gu = llm.generate(
        intent="recommendation_explanation",
        user_message="મારે કયું ખાતર વાપરવું?",
        language="gu",
        agri_context=agri_context,
        rag_context=[],
        conversation_history=[],
        warnings=[salinity_warning]
    )

    # Must preserve the salinity warning and recommend gypsum/compost amendment only
    assert "Agricultural Gypsum" in ans_gu
    assert "SALINITY / ALKALINITY LOCKOUT" in ans_gu

def test_crop_mismatch_warning_preserved(llm):
    mismatch_warning = "⚠️ CROP MISMATCH DETECTED: Selected crop is 'Guava', but leaf image is diagnosed as 'Papaya'."
    agri_context = {"crop": "Guava"}

    ans_hi = llm.generate(
        intent="recommendation_explanation",
        user_message="मुझे क्या उपचार करना चाहिए?",
        language="hi",
        agri_context=agri_context,
        rag_context=[],
        conversation_history=[],
        warnings=[mismatch_warning]
    )
    assert "CROP MISMATCH DETECTED" in ans_hi


def test_extract_crop_handles_brinal_typo():
    assert IntentService.extract_crop("i am planning to grow brinal give me tips") == "Brinjal"


def test_crop_guardrail_filters_and_refuses_missing_crop():
    from app.services.chat_service import ChatOrchestrationService

    guava_chunks = [
        {
            "chunk_id": "c1",
            "text": "Guava fertilizer schedule and pruning tips.",
            "metadata": {"crop": "Guava", "document_name": "guava_guide.pdf"},
            "score": 0.61,
        },
        {
            "chunk_id": "c2",
            "text": "General soil pH management for Guava orchards.",
            "metadata": {"crop": "General", "document_name": "general.pdf"},
            "score": 0.52,
        },
    ]
    assert ChatOrchestrationService._filter_rag_by_crop(guava_chunks, "Brinjal") == []
    assert len(ChatOrchestrationService._filter_rag_by_crop(guava_chunks, "Guava")) == 2

    guava_only_context = {
        "crop": "Guava",
        "recent_history_records": [{"crop": "Guava", "leaf_disease": "Guava_Healthy"}],
    }
    assert ChatOrchestrationService._has_matching_crop_record(guava_only_context, "Brinjal") is False
    assert ChatOrchestrationService._has_matching_crop_record(guava_only_context, "Guava") is True

    msg_en = ChatOrchestrationService._no_crop_knowledge_message("Brinjal", "en")
    msg_gu = ChatOrchestrationService._no_crop_knowledge_message("Brinjal", "gu")
    msg_hi = ChatOrchestrationService._no_crop_knowledge_message("Brinjal", "hi")
    assert "Brinjal" in msg_en and "no" in msg_en.lower()
    assert "Brinjal" in msg_gu
    assert "Brinjal" in msg_hi


def test_multi_test_comparison_and_vision_messages(llm):
    agri_context = {
        "crop": "Guava",
        "compared_records": [
            {"sample_id": "SAMPLE_1", "crop": "Guava", "leaf_disease": "Guava_Healthy", "leaf_confidence": 92.0, "overall_risk_level": "Low"},
            {"sample_id": "SAMPLE_2", "crop": "Guava", "leaf_disease": "Guava_Rust", "leaf_confidence": 85.5, "overall_risk_level": "Moderate"},
        ],
    }
    ans = llm.generate(
        intent="diagnosis_explanation",
        user_message="Compare these two tests",
        language="en",
        agri_context=agri_context,
        rag_context=[],
        conversation_history=[],
        warnings=[],
    )
    assert "SAMPLE_1" in ans and "SAMPLE_2" in ans
    assert "Guava_Healthy" in ans and "Guava_Rust" in ans

    msgs = llm._build_openai_messages(
        intent="diagnosis_explanation",
        user_message="What spots do you see across all 3 images?",
        language="en",
        agri_context=agri_context,
        rag_context=[],
        conversation_history=[],
        warnings=[],
        image_data_urls=[
            {"label": "Guava (SAMPLE_1)", "url": "data:image/jpeg;base64,AAAA"},
            {"label": "Guava (SAMPLE_2)", "url": "data:image/jpeg;base64,BBBB"},
            {"label": "Guava (SAMPLE_3)", "url": "data:image/jpeg;base64,CCCC"},
        ],
    )
    user_content = msgs[-1]["content"]
    assert isinstance(user_content, list)
    assert user_content[0]["type"] == "text"
    image_parts = [p for p in user_content if p.get("type") == "image_url"]
    assert len(image_parts) == 3
