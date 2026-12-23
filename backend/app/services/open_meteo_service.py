"""Short-lived, profile-scoped weather lookup using Open-Meteo's free API."""

from __future__ import annotations

import copy
import hashlib
import logging
import math
import threading
import time
from datetime import datetime, timezone
from typing import Any

import httpx

logger = logging.getLogger(__name__)

_GEOCODING_URL = "https://geocoding-api.open-meteo.com/v1/search"
_FORECAST_URL = "https://api.open-meteo.com/v1/forecast"
_SOURCE_URL = "https://open-meteo.com/"
_LICENSE_URL = "https://creativecommons.org/licenses/by/4.0/"

_COPY: dict[str, dict[str, str]] = {
    "en": {
        "no_location": "Add a village or city and district to your profile to get local weather.",
        "not_found": "We could not match this saved location. Check the village, district, and state in your profile.",
        "unavailable": "The forecast is temporarily unavailable. Your crop calendar and pest guide are still available.",
        "stale": "Open-Meteo is temporarily unavailable. This is the last cached forecast.",
        "caveat": "Forecasts can change and may not match your field. Use them with observed crop symptoms, not as a diagnosis, and follow official local advisories.",
        "not_reported": "not reported",
        "rain_title": "Rain planning note",
        "rain_message": "Rain may reach {rain:.0f} mm on {date}; precipitation chance: {chance}. Check field drainage and local advisories.",
        "heat_title": "High-temperature planning note",
        "heat_message": "The forecast high is {temperature:.0f} °C on {date}. Check crop and soil moisture conditions and follow local irrigation guidance.",
        "wind_title": "Wind planning note",
        "wind_message": "Wind may reach {wind:.0f} km/h on {date}. Secure loose materials and check local advisories.",
        "clear": "Clear sky", "mainly_clear": "Mainly clear", "partly_cloudy": "Partly cloudy", "overcast": "Overcast",
        "fog": "Fog", "drizzle": "Drizzle", "freezing_drizzle": "Freezing drizzle", "rain": "Rain", "freezing_rain": "Freezing rain",
        "snow": "Snow", "snow_grains": "Snow grains", "rain_showers": "Rain showers", "snow_showers": "Snow showers",
        "thunderstorm": "Thunderstorm", "thunderstorm_hail": "Thunderstorm with hail", "unknown": "Weather conditions",
    },
    "gu": {
        "no_location": "સ્થાનિક હવામાન માટે પ્રોફાઇલમાં ગામ અથવા શહેર અને જિલ્લો ઉમેરો.",
        "not_found": "સાચવેલું સ્થાન મળ્યું નથી. પ્રોફાઇલમાં ગામ, જિલ્લો અને રાજ્ય તપાસો.",
        "unavailable": "હવામાન આગાહી અત્યારે ઉપલબ્ધ નથી. પાક કેલેન્ડર અને જીવાત માર્ગદર્શન ઉપલબ્ધ છે.",
        "stale": "Open-Meteo અત્યારે ઉપલબ્ધ નથી. આ છેલ્લી સાચવેલી આગાહી છે.",
        "caveat": "આગાહી બદલાઈ શકે છે અને ખેતરની સ્થિતિથી જુદી હોઈ શકે છે. તેને પાકનાં દેખાતા લક્ષણો સાથે જુઓ, નિદાન તરીકે નહીં; સત્તાવાર સ્થાનિક સલાહ અનુસરો.",
        "not_reported": "જણાવાયું નથી",
        "rain_title": "વરસાદ આયોજન નોંધ",
        "rain_message": "{date}ના રોજ {rain:.0f} મિમી સુધી વરસાદ થઈ શકે છે; વરસાદની શક્યતા: {chance}. ખેતરના નિકાલ અને સ્થાનિક સલાહ તપાસો.",
        "heat_title": "વધુ તાપમાન આયોજન નોંધ",
        "heat_message": "{date}ના રોજ મહત્તમ તાપમાન {temperature:.0f} °C રહેવાની આગાહી છે. પાક અને જમીનની ભેજ તપાસો તથા સ્થાનિક સિંચાઈ સલાહ અનુસરો.",
        "wind_title": "પવન આયોજન નોંધ",
        "wind_message": "{date}ના રોજ પવનની ઝડપ {wind:.0f} કિમી/કલાક સુધી જઈ શકે છે. છૂટક સામાન સુરક્ષિત કરો અને સ્થાનિક સલાહ તપાસો.",
        "clear": "સ્વચ્છ આકાશ", "mainly_clear": "મોટેભાગે સ્વચ્છ", "partly_cloudy": "આંશિક વાદળછાયું", "overcast": "વાદળછાયું",
        "fog": "ધુમ્મસ", "drizzle": "ઝરમર વરસાદ", "freezing_drizzle": "ઠંડો ઝરમર વરસાદ", "rain": "વરસાદ", "freezing_rain": "ઠંડો વરસાદ",
        "snow": "બરફવર્ષા", "snow_grains": "બરફના કણો", "rain_showers": "ઝાપટાં", "snow_showers": "બરફનાં ઝાપટાં",
        "thunderstorm": "વાવાઝોડું", "thunderstorm_hail": "કરા સાથે વાવાઝોડું", "unknown": "હવામાન સ્થિતિ",
    },
    "hi": {
        "no_location": "स्थानीय मौसम पाने के लिए प्रोफ़ाइल में गाँव या शहर और जिला जोड़ें।",
        "not_found": "सहेजा गया स्थान नहीं मिला। प्रोफ़ाइल में गाँव, जिला और राज्य जाँचें।",
        "unavailable": "मौसम पूर्वानुमान अभी उपलब्ध नहीं है। फसल कैलेंडर और कीट मार्गदर्शन उपलब्ध हैं।",
        "stale": "Open-Meteo अभी उपलब्ध नहीं है। यह पिछला सहेजा गया पूर्वानुमान है।",
        "caveat": "पूर्वानुमान बदल सकता है और खेत की स्थिति से अलग हो सकता है। इसे देखे गए फसल लक्षणों के साथ समझें, निदान न मानें; आधिकारिक स्थानीय सलाह मानें।",
        "not_reported": "उपलब्ध नहीं",
        "rain_title": "बारिश की योजना संबंधी सूचना",
        "rain_message": "{date} को {rain:.0f} मिमी तक बारिश हो सकती है; वर्षा की संभावना: {chance}। खेत की जल निकासी और स्थानीय सलाह जाँचें।",
        "heat_title": "अधिक तापमान की योजना संबंधी सूचना",
        "heat_message": "{date} को अधिकतम तापमान {temperature:.0f} °C रहने का अनुमान है। फसल और मिट्टी की नमी जाँचें और स्थानीय सिंचाई सलाह मानें।",
        "wind_title": "हवा की योजना संबंधी सूचना",
        "wind_message": "{date} को हवा की गति {wind:.0f} किमी/घंटा तक हो सकती है। ढीली वस्तुएँ सुरक्षित रखें और स्थानीय सलाह जाँचें।",
        "clear": "साफ़ आसमान", "mainly_clear": "अधिकतर साफ़", "partly_cloudy": "आंशिक बादल", "overcast": "बादल छाए हुए",
        "fog": "कोहरा", "drizzle": "बूंदाबांदी", "freezing_drizzle": "जमाव वाली बूंदाबांदी", "rain": "बारिश", "freezing_rain": "जमाव वाली बारिश",
        "snow": "बर्फ़बारी", "snow_grains": "बर्फ़ के कण", "rain_showers": "बारिश की बौछारें", "snow_showers": "बर्फ़ की बौछारें",
        "thunderstorm": "आंधी-तूफ़ान", "thunderstorm_hail": "ओलों के साथ आंधी-तूफ़ान", "unknown": "मौसम की स्थिति",
    },
}


class OpenMeteoService:
    """Geocodes a saved farm place and returns a cached three-day forecast."""

    _cache: dict[str, tuple[float, float, dict[str, Any]]] = {}
    _cache_lock = threading.Lock()
    # A three-hour cache keeps the free service within its shared per-IP quota
    # for a small pilot while leaving time for forecast updates during the day.
    _success_ttl_seconds = 3 * 60 * 60
    _failure_ttl_seconds = 2 * 60
    _max_stale_seconds = 12 * 60 * 60
    _request_timeout_seconds = 4.0
    _cache_limit = 128

    @staticmethod
    def _language(language: str | None) -> str:
        key = (language or "en").lower().split("-")[0]
        return key if key in _COPY else "en"

    @staticmethod
    def _country_code(country: str | None) -> str | None:
        text = (country or "").strip().casefold()
        if text in {"india", "bharat", "ભારત", "भारत"}:
            return "IN"
        if len(text) == 2 and text.isalpha():
            return text.upper()
        return None

    @staticmethod
    def _queries(village: str | None, district: str | None, state: str | None) -> list[tuple[str, str]]:
        village = (village or "").strip()
        district = (district or "").strip()
        state = (state or "").strip()
        candidates: list[tuple[str, str]] = []
        for label, place in (("village", village), ("district", district)):
            if not place:
                continue
            name = f"{place}, {state}" if state and label != "state" and place.casefold() != state.casefold() else place
            if all(existing.casefold() != name.casefold() for existing, _ in candidates):
                candidates.append((name, label))
        return candidates

    @staticmethod
    def _number(value: Any) -> float | None:
        try:
            number = float(value)
        except (TypeError, ValueError):
            return None
        return number if math.isfinite(number) else None

    @staticmethod
    def _weather_condition(code: Any, language: str) -> str:
        try:
            code = int(code)
        except (TypeError, ValueError):
            return _COPY[language]["unknown"]
        groups = (
            ("clear", {0}),
            ("mainly_clear", {1}),
            ("partly_cloudy", {2}),
            ("overcast", {3}),
            ("fog", {45, 48}),
            ("drizzle", {51, 53, 55}),
            ("freezing_drizzle", {56, 57}),
            ("rain", {61, 63, 65}),
            ("freezing_rain", {66, 67}),
            ("snow", {71, 73, 75}),
            ("snow_grains", {77}),
            ("rain_showers", {80, 81, 82}),
            ("snow_showers", {85, 86}),
            ("thunderstorm_hail", {96, 99}),
            ("thunderstorm", {95}),
        )
        key = next((name for name, codes in groups if code in codes), "unknown")
        return _COPY[language][key]

    def get_forecast(
        self,
        *,
        village: str | None,
        district: str | None,
        state: str | None,
        country: str | None,
        language: str | None,
        latitude: float | None = None,
        longitude: float | None = None,
        location_label: str | None = None,
    ) -> dict[str, Any]:
        lang = self._language(language)
        words = _COPY[lang]
        if (latitude is None) != (longitude is None):
            return self._unavailable("invalid_location", words["unavailable"])
        if latitude is not None and longitude is not None:
            if not (-90 <= latitude <= 90 and -180 <= longitude <= 180):
                return self._unavailable("invalid_location", words["unavailable"])
            # Coarsen again on the server as a second privacy boundary.
            latitude = round(float(latitude), 2)
            longitude = round(float(longitude), 2)
            queries: list[tuple[str, str]] = []
            place = {
                "name": (location_label or "Current farm area").strip(),
                "latitude": latitude,
                "longitude": longitude,
                "timezone": None,
                "precision": "approximate_gps",
            }
            key_parts = [lang, "approximate_gps", f"{latitude:.2f}", f"{longitude:.2f}"]
        else:
            queries = self._queries(village, district, state)
            place = None
            key_parts = [lang, country or "", *(name for name, _ in queries)]
        if not queries and place is None:
            return self._unavailable("no_location", words["no_location"])

        # Only a digest is used as the in-memory cache key; coordinates are not persisted.
        cache_key = hashlib.sha256("|".join(key_parts).casefold().encode("utf-8")).hexdigest()
        now = time.monotonic()
        stale_result: dict[str, Any] | None = None
        stale_created_at: float | None = None
        with self._cache_lock:
            cached = self._cache.get(cache_key)
            if cached:
                expires_at, created_at, cached_result = cached
                if expires_at > now:
                    return copy.deepcopy(cached_result)
                if cached_result.get("status") == "available" and now - created_at <= self._max_stale_seconds:
                    stale_result = copy.deepcopy(cached_result)
                    stale_created_at = created_at
                else:
                    self._cache.pop(cache_key, None)

        country_code = self._country_code(country)
        try:
            if place is None:
                place = self._geocode(queries, country_code, lang)
            if place is None:
                if stale_result is not None and stale_created_at is not None:
                    return self._mark_stale(cache_key, stale_result, stale_created_at, words)
                result = self._unavailable("location_not_found", words["not_found"])
                self._store(cache_key, result, self._failure_ttl_seconds)
                return result
            result = self._forecast(place, lang, words)
            self._store(cache_key, result, self._success_ttl_seconds)
            return copy.deepcopy(result)
        except Exception as exc:
            # Never include the submitted village/district in logs or API errors.
            logger.warning("Open-Meteo request failed (%s)", type(exc).__name__)
            if stale_result is not None and stale_created_at is not None:
                return self._mark_stale(cache_key, stale_result, stale_created_at, words)
            result = self._unavailable("provider_unavailable", words["unavailable"])
            self._store(cache_key, result, self._failure_ttl_seconds)
            return result

    @classmethod
    def _store(cls, key: str, result: dict[str, Any], ttl: int) -> None:
        with cls._cache_lock:
            if len(cls._cache) >= cls._cache_limit:
                expired = [cache_key for cache_key, (expires, _, _) in cls._cache.items() if expires <= time.monotonic()]
                for cache_key in expired:
                    cls._cache.pop(cache_key, None)
                if len(cls._cache) >= cls._cache_limit:
                    cls._cache.pop(next(iter(cls._cache)))
            now = time.monotonic()
            cls._cache[key] = (now + ttl, now, copy.deepcopy(result))

    @classmethod
    def _mark_stale(
        cls,
        key: str,
        result: dict[str, Any],
        created_at: float,
        words: dict[str, str],
    ) -> dict[str, Any]:
        result["is_stale"] = True
        result["stale_notice"] = words["stale"]
        with cls._cache_lock:
            cls._cache[key] = (
                time.monotonic() + cls._failure_ttl_seconds,
                created_at,
                copy.deepcopy(result),
            )
        return result

    @staticmethod
    def _unavailable(status: str, message: str) -> dict[str, Any]:
        return {"status": status, "message": message}

    @staticmethod
    def _geocode(
        queries: list[tuple[str, str]], country_code: str | None, language: str
    ) -> dict[str, Any] | None:
        for query, precision in queries:
            params: dict[str, Any] = {"name": query, "count": 10, "language": language, "format": "json"}
            if country_code:
                params["countryCode"] = country_code
            response = httpx.get(
                _GEOCODING_URL,
                params=params,
                timeout=OpenMeteoService._request_timeout_seconds,
            )
            response.raise_for_status()
            decoded = response.json()
            if not isinstance(decoded, dict):
                raise ValueError("invalid geocoding response")
            locations = decoded.get("results") or []
            locations = [item for item in locations if isinstance(item, dict) and OpenMeteoService._number(item.get("latitude")) is not None and OpenMeteoService._number(item.get("longitude")) is not None]
            if not locations:
                continue
            wanted_state = query.rsplit(",", 1)[1].strip().casefold() if "," in query else ""
            locations.sort(key=lambda item: (
                0 if wanted_state and str(item.get("admin1", "")).casefold() == wanted_state else 1,
                0 if str(item.get("name", "")).strip().casefold() == query.split(",", 1)[0].strip().casefold() else 1,
                -(OpenMeteoService._number(item.get("population")) or 0),
            ))
            selected = locations[0]
            name_parts = [str(selected.get("name") or "").strip()]
            for field in ("admin2", "admin1", "country"):
                value = str(selected.get(field) or "").strip()
                if field == "admin2" and value.casefold().endswith(" district"):
                    value = value[: -len(" district")].strip()
                if value and value.casefold() not in {part.casefold() for part in name_parts}:
                    name_parts.append(value)
            return {
                "name": ", ".join(name_parts),
                "latitude": OpenMeteoService._number(selected["latitude"]),
                "longitude": OpenMeteoService._number(selected["longitude"]),
                "timezone": selected.get("timezone"),
                "precision": precision,
            }
        return None

    @staticmethod
    def _forecast(place: dict[str, Any], language: str, words: dict[str, str]) -> dict[str, Any]:
        params = {
            "latitude": place["latitude"],
            "longitude": place["longitude"],
            "current": "temperature_2m,relative_humidity_2m,apparent_temperature,precipitation,weather_code,wind_speed_10m",
            "daily": "weather_code,temperature_2m_max,temperature_2m_min,precipitation_sum,precipitation_probability_max,wind_speed_10m_max",
            "forecast_days": 3,
            "timezone": "auto",
            "temperature_unit": "celsius",
            "wind_speed_unit": "kmh",
            "precipitation_unit": "mm",
        }
        response = httpx.get(
            _FORECAST_URL,
            params=params,
            timeout=OpenMeteoService._request_timeout_seconds,
        )
        response.raise_for_status()
        payload = response.json()
        if not isinstance(payload, dict):
            raise ValueError("invalid forecast response")
        current_raw = payload.get("current") or {}
        daily_raw = payload.get("daily") or {}
        if not isinstance(current_raw, dict) or not isinstance(daily_raw, dict):
            raise ValueError("invalid forecast shape")

        current = {
            "time": current_raw.get("time"),
            "temperature_c": OpenMeteoService._number(current_raw.get("temperature_2m")),
            "apparent_temperature_c": OpenMeteoService._number(current_raw.get("apparent_temperature")),
            "relative_humidity_pct": OpenMeteoService._number(current_raw.get("relative_humidity_2m")),
            "precipitation_mm": OpenMeteoService._number(current_raw.get("precipitation")),
            "wind_speed_kmh": OpenMeteoService._number(current_raw.get("wind_speed_10m")),
            "weather_code": current_raw.get("weather_code"),
            "condition": OpenMeteoService._weather_condition(current_raw.get("weather_code"), language),
        }
        times = daily_raw.get("time") or []
        daily: list[dict[str, Any]] = []
        for index, day in enumerate(times[:3]):
            item = {
                "date": day,
                "temperature_max_c": OpenMeteoService._at(daily_raw, "temperature_2m_max", index),
                "temperature_min_c": OpenMeteoService._at(daily_raw, "temperature_2m_min", index),
                "precipitation_sum_mm": OpenMeteoService._at(daily_raw, "precipitation_sum", index),
                "precipitation_probability_max_pct": OpenMeteoService._at(daily_raw, "precipitation_probability_max", index),
                "wind_speed_max_kmh": OpenMeteoService._at(daily_raw, "wind_speed_10m_max", index),
                "weather_code": OpenMeteoService._at(daily_raw, "weather_code", index),
            }
            item["condition"] = OpenMeteoService._weather_condition(item["weather_code"], language)
            daily.append(item)
        if not daily or current["temperature_c"] is None:
            raise ValueError("forecast has no usable daily/current data")

        return {
            "status": "available",
            "location": place["name"],
            "location_precision": place["precision"],
            "timezone": payload.get("timezone") or place.get("timezone"),
            "updated_at": datetime.now(timezone.utc).isoformat(),
            "current": current,
            "daily": daily,
            "alerts": OpenMeteoService._alerts(daily, words),
            "caveat": words["caveat"],
            "attribution": "Weather data by Open-Meteo.com (CC BY 4.0)",
            "attribution_url": _SOURCE_URL,
            "license_url": _LICENSE_URL,
        }

    @staticmethod
    def _at(data: dict[str, Any], key: str, index: int) -> float | None:
        values = data.get(key)
        if not isinstance(values, list) or index >= len(values):
            return None
        return OpenMeteoService._number(values[index])

    @staticmethod
    def _alerts(daily: list[dict[str, Any]], words: dict[str, str]) -> list[dict[str, Any]]:
        alerts: list[dict[str, Any]] = []
        for day in daily:
            forecast_date = str(day.get("date") or "")
            rain = day.get("precipitation_sum_mm")
            probability = day.get("precipitation_probability_max_pct")
            high = day.get("temperature_max_c")
            wind = day.get("wind_speed_max_kmh")
            if rain is not None and (rain >= 25 or (rain >= 12 and (probability or 0) >= 80)):
                chance = f"{probability:.0f}%" if probability is not None else words["not_reported"]
                alerts.append({
                    "type": "rain",
                    "severity": "caution",
                    "date": forecast_date,
                    "title": words["rain_title"],
                    "message": words["rain_message"].format(rain=rain, chance=chance, date=forecast_date),
                })
            if high is not None and high >= 38:
                alerts.append({
                    "type": "heat",
                    "severity": "caution",
                    "date": forecast_date,
                    "title": words["heat_title"],
                    "message": words["heat_message"].format(temperature=high, date=forecast_date),
                })
            if wind is not None and wind >= 40:
                alerts.append({
                    "type": "wind",
                    "severity": "caution",
                    "date": forecast_date,
                    "title": words["wind_title"],
                    "message": words["wind_message"].format(wind=wind, date=forecast_date),
                })
        return alerts

