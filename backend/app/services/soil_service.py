import json
from typing import Dict, Any, List, Optional
import joblib
import pandas as pd
import shap
from app.core.config import settings


# Observed min/max in the 2,073-row dataset used by the soil training notebook.
TRAINING_FEATURE_RANGES = {
    "pH": (6.15, 8.51),
    "Conductivity": (1.13, 10025.74),
    "Nitrogen": (193.34, 196.78),
    "Phosphorus": (39.99, 50.70),
    "Potassium": (165.08, 263.57),
    "Copper": (0.56, 0.71),
    "Ferrous": (4.73, 5.46),
    "Manganese": (6.27, 6.50),
    "Sulphur": (35.07, 45.38),
    "Zinc": (1.30, 1.36),
}


class SoilHealthService:
    """
    XGBoost Soil Health Classifier (Model 1) with local SHAP feature attribution.
    Target: Soil_Status_Binary (1 = Healthy, 0 = Unhealthy).
    Schema: 10 core soil physicochemical features (pH, Conductivity, Nitrogen,
    Phosphorus, Potassium, Copper, Ferrous, Manganese, Sulphur, Zinc).
    """

    def __init__(self):
        self.model = None
        self.feature_columns = []
        self.explainer = None
        self.is_loaded = False
        self._load()

    def _load(self):
        if settings.SOIL_MODEL_PATH.exists() and settings.SOIL_FEATURES_PATH.exists():
            self.model = joblib.load(str(settings.SOIL_MODEL_PATH))
            with open(settings.SOIL_FEATURES_PATH, "r", encoding="utf-8") as f:
                self.feature_columns = json.load(f)
            self.explainer = shap.TreeExplainer(self.model)
            self.is_loaded = True
            print(f"[OK] Soil Health XGBoost model ({len(self.feature_columns)} features) loaded from {settings.SOIL_MODEL_PATH}")
        else:
            raise FileNotFoundError(f"Soil model artifacts missing in {settings.TRAINED_MODELS_DIR / 'soil'}")

    def preprocess_soil_input(self, crop: str, soil_dict: Dict[str, Any]) -> pd.DataFrame:
        """
        Aligns raw dictionary readings to the exact 10-feature schema.
        """
        default_sensor_medians = {
            'pH': 7.35,
            'Conductivity': 1104.0,
            'Nitrogen': 195.1,
            'Phosphorus': 45.2,
            'Potassium': 213.0,
            'Copper': 0.63,
            'Ferrous': 5.09,
            'Manganese': 6.38,
            'Sulphur': 40.3,
            'Zinc': 1.33,
        }

        row = {}
        for feat in self.feature_columns:
            val = soil_dict.get(feat, default_sensor_medians.get(feat, 0.0))
            try:
                row[feat] = float(val) if val is not None and not pd.isna(val) else default_sensor_medians.get(feat, 0.0)
            except (ValueError, TypeError):
                row[feat] = default_sensor_medians.get(feat, 0.0)

        return pd.DataFrame([row], columns=self.feature_columns)

    def predict(self, crop: str, soil_dict: Dict[str, Any]) -> Dict[str, Any]:
        """
        Runs XGBoost inference and extracts SHAP feature impact.
        """
        if not self.is_loaded:
            raise RuntimeError("Soil health model is not loaded")

        aligned_df = self.preprocess_soil_input(crop, soil_dict)
        prob_healthy = float(self.model.predict_proba(aligned_df)[0, 1])
        pred_class = int(prob_healthy >= 0.5)
        out_of_training_range = [
            feature
            for feature, (minimum, maximum) in TRAINING_FEATURE_RANGES.items()
            if feature in aligned_df
            and not minimum <= float(aligned_df.iloc[0][feature]) <= maximum
        ]
        status = (
            "Inconclusive"
            if out_of_training_range
            else ("Healthy" if pred_class == 1 else "Unhealthy")
        )
        confidence = (
            0.0
            if out_of_training_range
            else (prob_healthy if pred_class == 1 else (1.0 - prob_healthy))
        )

        top_shap_features = []
        try:
            if self.explainer:
                shap_res = self.explainer(aligned_df)
                shap_vals = shap_res.values[0]
                feature_impacts = []
                for feat_name, impact, measured_val in zip(self.feature_columns, shap_vals, aligned_df.iloc[0]):
                    feature_impacts.append({
                        "feature": feat_name,
                        "shap_value": round(float(impact), 4),
                        "measured_value": round(float(measured_val), 2),
                        "direction": "Pushes Healthy" if impact > 0 else "Pushes Unhealthy"
                    })
                top_shap_features = sorted(feature_impacts, key=lambda x: abs(x["shap_value"]), reverse=True)[:6]
        except Exception as e:
            print(f"SHAP explanation note: {e}")

        return {
            "crop": crop.capitalize(),
            "status": status,
            "class": pred_class,
            "p_healthy": round(prob_healthy, 4),
            "confidence": round(confidence * 100.0, 2),
            "out_of_training_range": out_of_training_range,
            "top_shap_features": top_shap_features
        }
