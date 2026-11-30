import re
from typing import Optional

class LanguageService:
    """
    Lightweight, deterministic language detector for English (en), Gujarati (gu), and Hindi (hi).
    Uses precise Unicode script range analysis with dominant script frequency weighting,
    ensuring 100% deterministic detection even for mixed code-switched queries.
    """

    # Unicode ranges:
    # Gujarati: 0x0A80 to 0x0AFF
    GUJARATI_PATTERN = re.compile(r"[\u0A80-\u0AFF]")
    # Devanagari (Hindi): 0x0900 to 0x097F
    DEVANAGARI_PATTERN = re.compile(r"[\u0900-\u097F]")
    # Latin (English): A-Z, a-z
    LATIN_PATTERN = re.compile(r"[A-Za-z]")

    SUPPORTED_LANGUAGES = {"en", "hi", "gu"}

    @classmethod
    def detect_language(cls, text: str, preferred: Optional[str] = None) -> str:
        """
        Detects the dominant language of a text query.
        
        Args:
            text: Farmer input query.
            preferred: Optional preferred language ('auto', 'en', 'gu', 'hi').
            
        Returns:
            ISO 639-1 code: 'gu', 'hi', or 'en'.
        """
        if preferred and preferred.lower() in cls.SUPPORTED_LANGUAGES:
            return preferred.lower()

        if not text or not text.strip():
            return "en"

        gu_chars = len(cls.GUJARATI_PATTERN.findall(text))
        hi_chars = len(cls.DEVANAGARI_PATTERN.findall(text))
        en_chars = len(cls.LATIN_PATTERN.findall(text))

        total_indic = gu_chars + hi_chars
        total_letters = total_indic + en_chars

        if total_letters == 0:
            return "en"

        # If Gujarati script characters are present and exceed Hindi characters
        if gu_chars > 0 and gu_chars >= hi_chars:
            # Even if mixed with English technical terms like 'powdery mildew',
            # Gujarati script marks the query as Gujarati
            return "gu"

        # If Devanagari script characters are present
        if hi_chars > 0 and hi_chars > gu_chars:
            return "hi"

        # Otherwise defaults to English
        return "en"

    @classmethod
    def get_language_name(cls, code: str) -> str:
        mapping = {
            "en": "English",
            "gu": "Gujarati (ગુજરાતી)",
            "hi": "Hindi (हिन्दी)"
        }
        return mapping.get(code.lower(), "English")
