import re
from typing import Tuple, Optional

class IntentService:
    """
    Multilingual Intent Classifier and Entity Extractor across English, Gujarati, and Hindi.
    Routes queries to specialized explainers, grounding pipelines, or RAG knowledge retrieval.
    """

    CROP_SYNONYMS = {
        "guava": ["guava", "જામફળ", "અમરૂદ", "अमरूद"],
        "papaya": ["papaya", "પપૈયા", "પપૈયું", "પપીતા", "पपीता", "पपीते"],
        "brinjal": ["brinjal", "brinal", "eggplant", "રીંગણ", "રીંગણા", "વાંગણ", "बैंगन"],
        "castor": ["castor", "એરંડા", "દિવેલા", "अरंडी"],
        "cumin": ["cumin", "જીરું", "જીરૂ", "જીરા", "जीरा", "ज़ीरा"]
    }

    @classmethod
    def extract_crop(cls, text: str) -> Optional[str]:
        """Extracts supported crop name from query if mentioned."""
        lower_text = text.lower()
        for canonical, aliases in cls.CROP_SYNONYMS.items():
            for alias in aliases:
                if alias.lower() in lower_text:
                    return canonical.capitalize()
        return None

    @classmethod
    def classify_intent(
        cls,
        message: str,
        has_diagnosis: bool = False,
        has_crop: bool = False,
        has_leaf_diagnosis: bool = False,
        has_soil_result: bool = False,
    ) -> str:
        """
        Classifies intent based on query semantics and available session context.
        """
        text = message.lower()

        # 1. Grad-CAM / Saliency Heatmap explanation
        if any(w in text for w in [
            "gradcam", "grad-cam", "heatmap", "heat map", "highlight", "highlighted", "red area",
            "હાઇલાઇટ", "હીટમેપ", "લાલ ભાગ", "લાલ વિસ્તાર", "કાળા ડાઘ",
            "हाइलाइट", "हीटमैप", "लाल क्षेत्र", "रंगीन हिस्सा"
        ]):
            return "gradcam_explanation"

        # 2. SHAP / Feature attribution explanation
        if any(w in text for w in [
            "shap", "feature", "importance", "why is nitrogen", "why is ec", "why is ph", "why is conductivity",
            "શા માટે નાઇટ્રોજન", "શા માટે ph", "શા માટે conductivity", "શા માટે ખાતર", "શા માટે મહત્વપૂર્ણ",
            "नाइट्रोजन क्यों", "पीएच क्यों", "चालकता क्यों", "महत्वपूर्ण क्यों"
        ]):
            return "shap_explanation"

        # 3. Model confidence explanation
        if any(w in text for w in [
            "confidence", "certain", "uncertain", "accuracy", "sure",
            "કોન્ફિડન્સ", "વિશ્વાસ", "ચોક્કસ", "અનિશ્ચિત", "સાચું છે",
            "कॉन्फिडेंस", "सटीकता", "विश्वास", "अनिश्चित", "पक्का"
        ]):
            return "confidence_explanation"

        # Short follow-ups such as "explain in simple terms" refer to the
        # selected diagnosis. Without this check they fall through to crop_faq
        # and can expose raw retrieved PDF passages in the chat answer.
        if has_diagnosis and any(w in text for w in [
            "explain", "simple term", "simple words", "in simple", "what does this mean",
            "meaning of this", "explain this", "સમજાવો", "સરળ ભાષા", "સરળ શબ્દો",
            "આનો અર્થ", "समझाएं", "समझाइए", "आसान भाषा", "सरल शब्द", "इसका मतलब",
        ]):
            if has_soil_result and not has_leaf_diagnosis:
                return "soil_explanation"
            return "diagnosis_explanation"

        # 4. Leaf disease prediction / Diagnosis / Past test explanation
        if any(w in text for w in [
            "what disease", "which disease", "diagnosed", "diagnosis", "predicted", "infection",
            "previous", "last test", "past test", "compare", "history",
            "કયો રોગ", "કઈ બીમારી", "રોગ શું છે", "રોગ કયો", "શું થયું છે", "રોગનું નામ",
            "અગાઉ", "પહેલા", "સરખાવ", "ઇતિહાસ",
            "कौन सी बीमारी", "कौन सा रोग", "रोग क्या है", "क्या हुआ है", "निदान",
            "पिछल", "पुरान", "तुलना"
        ]):
            return "diagnosis_explanation"

        # 5. Soil health explanation
        if any(w in text for w in [
            "soil", "conductivity", "salinity", "soil health", "soil result", "soil test", "soil status", "soil report",
            "માટી", "જમીન", "માટી આરોગ્ય", "માટી રિપોર્ટ", "જમીન રિપોર્ટ", "માટી પરિણામ", "જમીનનું સ્વાસ્થ્ય",
            "मृदा", "मिट्टी", "मृदा स्वास्थ्य", "मिट्टी रिपोर्ट", "मिट्टी परीक्षण", "मिट्टी का स्वास्थ्य", "लवणता"
        ]):
            return "soil_explanation"

        # 6. Recommendation / Treatment / Advisory
        if any(w in text for w in [
            "recommend", "recommendation", "treatment", "medicine", "spray", "pesticide", "fertilizer",
            "dosage", "how to cure", "remedy",
            "દવા", "ખાતર", "છાંટવું", "ઉપચાર", "ઇલાજ", "ભલામણ", "શું કરવું", "નિયંત્રણ",
            "दवा", "दवाई", "खाद", "स्प्रे", "उपचार", "इलाज", "सिफारिश", "क्या करें", "रोकथाम"
        ]):
            if has_diagnosis:
                return "recommendation_explanation"
            if not has_crop and not cls.extract_crop(message):
                return "missing_info"
            return "crop_faq"

        # 7. Vague / Missing Information prompt
        if any(w in text for w in [
            "what should i do", "help me", "suggest", "advice",
            "મને મદદ કરો", "શું કરવું જોઈએ", "સલાહ આપો",
            "मुझे मदद चाहिए", "क्या करना चाहिए", "सलाह दें"
        ]):
            if not has_diagnosis and not has_crop and not cls.extract_crop(message):
                return "missing_info"

        # Default fallback to Agricultural RAG FAQ
        return "crop_faq"
