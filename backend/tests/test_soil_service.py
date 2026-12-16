import numpy as np

from app.services.soil_service import SoilHealthService


class HealthyProbabilityModel:
    def predict_proba(self, readings):
        return np.array([[0.005, 0.995]])


def _service():
    service = SoilHealthService.__new__(SoilHealthService)
    service.model = HealthyProbabilityModel()
    service.feature_columns = [
        "pH",
        "Conductivity",
        "Nitrogen",
        "Phosphorus",
        "Potassium",
        "Copper",
        "Ferrous",
        "Manganese",
        "Sulphur",
        "Zinc",
    ]
    service.explainer = None
    service.is_loaded = True
    return service


def _typical_readings():
    return {
        "pH": 7.35,
        "Conductivity": 50,
        "Nitrogen": 195.1,
        "Phosphorus": 45.2,
        "Potassium": 213,
        "Copper": 0.63,
        "Ferrous": 5.09,
        "Manganese": 6.38,
        "Sulphur": 40.3,
        "Zinc": 1.33,
    }


def test_in_range_readings_keep_model_classification():
    result = _service().predict("Guava", _typical_readings())

    assert result["status"] == "Healthy"
    assert result["confidence"] == 99.5
    assert result["out_of_training_range"] == []


def test_out_of_training_range_readings_are_inconclusive():
    readings = _typical_readings()
    readings.update({"Nitrogen": 120, "Zinc": 0.4})

    result = _service().predict("Guava", readings)

    assert result["status"] == "Inconclusive"
    assert result["confidence"] == 0.0
    assert result["p_healthy"] == 0.995
    assert result["out_of_training_range"] == ["Nitrogen", "Zinc"]


def test_low_conductivity_alone_does_not_override_model_status():
    readings = _typical_readings()

    result = _service().predict("Guava", readings)

    assert result["status"] == "Healthy"
