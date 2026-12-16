from datetime import date
import time

import httpx

from app.api.routes import get_farm_planner
from app.services.farm_guidance_service import FarmGuidanceService
from app.services.open_meteo_service import OpenMeteoService


def test_saved_crops_are_normalized_and_duplicates_removed():
    service = FarmGuidanceService()

    result = service.build(
        crops="Guava, Cumin, GUAVA, Unknown",
        language="en",
    )

    assert [crop["key"] for crop in result["crops"]] == ["guava", "cumin"]
    assert result["selected_crop"] == "guava"
    assert result["calendar"]["crop"] == "Guava"


def test_cumin_calendar_marks_saved_language_and_current_month():
    service = FarmGuidanceService()

    result = service.build(
        crops="Cumin",
        language="gu",
        today=date(2026, 10, 18),
    )

    assert result["language"] == "gu"
    assert result["selected_crop"] == "cumin"
    assert result["calendar"]["current_month"] == 10
    assert result["calendar"]["months"][9]["is_current"] is True
    assert result["calendar"]["months"][9]["is_active"] is True
    assert "ICAR" in result["calendar"]["source_label"]
    assert result["pest_guidance"]["items"][0]["name"] == "થ્રિપ્સ અને સુકારો/ઝાળનાં લક્ષણો"


def test_no_saved_crop_has_no_crop_specific_guidance():
    service = FarmGuidanceService()

    result = service.build(crops=None, language="hi")

    assert result["crops"] == []
    assert result["calendar"] is None
    assert result["pest_guidance"] is None
    assert result["notice"]


def test_unsupported_crop_selection_falls_back_safely():
    service = FarmGuidanceService()

    result = service.build(
        crops="Brinjal",
        language="unknown",
        selected_crop="Wheat",
    )

    assert result["language"] == "en"
    assert result["selected_crop"] == "brinjal"
    assert result["selection_error"]


def test_open_meteo_returns_localized_three_day_outlook_and_rule_alerts(monkeypatch):
    calls = []

    class FakeResponse:
        def __init__(self, payload):
            self.payload = payload

        def raise_for_status(self):
            return None

        def json(self):
            return self.payload

    def fake_get(url, *, params, timeout):
        calls.append((url, params, timeout))
        if "geocoding-api" in url:
            return FakeResponse({"results": [{
                "name": "Anand",
                "admin1": "Gujarat",
                "admin2": "Anand",
                "country": "India",
                "latitude": 22.56,
                "longitude": 72.95,
                "timezone": "Asia/Kolkata",
                "population": 1000,
            }]})
        return FakeResponse({
            "timezone": "Asia/Kolkata",
            "current": {
                "time": "2026-12-16T12:00",
                "temperature_2m": 32,
                "relative_humidity_2m": 67,
                "apparent_temperature": 34,
                "precipitation": 1,
                "weather_code": 2,
                "wind_speed_10m": 15,
            },
            "daily": {
                "time": ["2026-12-16", "2026-12-17", "2026-12-18"],
                "temperature_2m_max": [39, 35, 36],
                "temperature_2m_min": [25, 24, 24],
                "precipitation_sum": [30, 0, 0],
                "precipitation_probability_max": [90, 10, 20],
                "wind_speed_10m_max": [45, 10, 10],
                "weather_code": [61, 2, 3],
            },
        })

    monkeypatch.setattr("app.services.open_meteo_service.httpx.get", fake_get)
    monkeypatch.setattr(OpenMeteoService, "_cache", {})
    service = OpenMeteoService()
    result = service.get_forecast(
        village="Anand",
        district="Anand",
        state="Gujarat",
        country="India",
        language="gu",
    )

    assert result["status"] == "available"
    assert result["location"] == "Anand, Gujarat, India"
    assert result["current"]["condition"] == "આંશિક વાદળછાયું"
    assert len(result["daily"]) == 3
    assert [alert["type"] for alert in result["alerts"]] == ["rain", "heat", "wind"]
    assert result["alerts"][0]["title"] == "વરસાદ આયોજન નોંધ"
    assert "Open-Meteo.com" in result["attribution"]
    assert calls[0][1]["name"] == "Anand, Gujarat"
    assert calls[0][1]["countryCode"] == "IN"
    assert calls[0][1]["language"] == "gu"

    cached = service.get_forecast(
        village="Anand",
        district="Anand",
        state="Gujarat",
        country="India",
        language="gu",
    )
    assert cached == result
    assert len(calls) == 2

    cache_key = next(iter(OpenMeteoService._cache))
    _, created_at, cached_result = OpenMeteoService._cache[cache_key]
    OpenMeteoService._cache[cache_key] = (time.monotonic() - 1, created_at, cached_result)

    def fail_request(*args, **kwargs):
        raise httpx.ConnectError("network unavailable")

    monkeypatch.setattr("app.services.open_meteo_service.httpx.get", fail_request)
    stale = service.get_forecast(
        village="Anand",
        district="Anand",
        state="Gujarat",
        country="India",
        language="gu",
    )
    assert stale["status"] == "available"
    assert stale["is_stale"] is True
    assert "છેલ્લી સાચવેલી આગાહી" in stale["stale_notice"]


def test_open_meteo_handles_missing_or_unmatched_locations(monkeypatch):
    monkeypatch.setattr(OpenMeteoService, "_cache", {})

    def fail_if_called(*args, **kwargs):
        raise AssertionError("The provider must not be called without a village or district.")

    monkeypatch.setattr("app.services.open_meteo_service.httpx.get", fail_if_called)
    service = OpenMeteoService()
    missing = service.get_forecast(village=None, district=None, state="Gujarat", country="India", language="en")
    assert missing["status"] == "no_location"

    class FakeResponse:
        def raise_for_status(self):
            return None

        def json(self):
            return {"results": []}

    monkeypatch.setattr("app.services.open_meteo_service.httpx.get", lambda *args, **kwargs: FakeResponse())
    unmatched = service.get_forecast(village="Unlisted Village", district=None, state="Gujarat", country="India", language="en")
    assert unmatched["status"] == "location_not_found"


def test_open_meteo_provider_failure_keeps_planner_available(monkeypatch):
    monkeypatch.setattr(OpenMeteoService, "_cache", {})

    def fail_request(*args, **kwargs):
        raise httpx.ConnectError("network unavailable")

    monkeypatch.setattr("app.services.open_meteo_service.httpx.get", fail_request)
    result = OpenMeteoService().get_forecast(
        village="Anand",
        district="Anand",
        state="Gujarat",
        country="India",
        language="hi",
    )

    assert result["status"] == "provider_unavailable"
    assert "पूर्वानुमान" in result["message"]


def test_authenticated_planner_uses_saved_profile_and_weather_service():
    profile = {
        "crops_cultivated": "Cumin, Guava",
        "preferred_language": "hi",
        "village_city": "Anand",
        "district": "Anand",
        "state": "Gujarat",
        "country": "India",
    }
    class StubWeatherService:
        def get_forecast(self, **kwargs):
            assert kwargs["village"] == "Anand"
            assert kwargs["language"] == "hi"
            return {"status": "available", "alerts": [], "current": {}, "daily": []}

    response = get_farm_planner(
        crop="Cumin",
        current=(({}, profile), {}),
        db=None,
        guidance_service=FarmGuidanceService(),
        weather_service=StubWeatherService(),
    )

    assert response["language"] == "hi"
    assert response["selected_crop"] == "cumin"
    assert response["location"].startswith("Anand")
    assert response["weather_status"] == "available"
    assert response["weather"]["status"] == "available"
    assert response["weather_alerts"] == []
