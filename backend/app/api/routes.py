import logging
import os
import uuid
import json
from pathlib import Path
from typing import List, Optional, Dict, Any

from fastapi import APIRouter, Depends, HTTPException, UploadFile, File, Form, Query, Request, status
from fastapi.responses import FileResponse, JSONResponse
from sqlalchemy import text
from sqlalchemy.orm import Session
from pydantic import BaseModel, Field
from pydantic import BaseModel, Field

from app.api.auth_routes import extract_user_identity, get_current_user, get_optional_current_user
from app.core.config import settings
from app.database.repository import BaseDiagnosisRepository, SqliteDiagnosisRepository
from app.database.mongo import is_mongo_connected
from app.api.deps import (
    get_db,
    get_diagnosis_repo,
    get_cnn_service,
    get_soil_service,
    get_kb_service,
    get_fertilizer_ml_service,
    get_integration_service,
    get_report_service,
    get_whatsapp_service,
    get_farm_guidance_service,
    get_weather_service,
)
from app.models.db_models import FarmerProfile
from app.schemas.diagnostic import (
    HealthResponse,
    ModelStatusResponse,
    SoilPredictionRequest,
    SoilPredictionResponse,
    LeafDiseasePredictionResponse,
    TopPrediction,
    ShapFeatureImpact,
    IntegratedAnalysisResponse,
    FertilizerPrescription,
    PlantProtectionAdvisory,
    RecommendationRequest
)
from app.services.cnn_service import CNNLeafDiseaseService
from app.services.soil_service import SoilHealthService
from app.services.fertilizer_service import AgronomicKnowledgeBase, FertilizerMLModel
from app.services.integration_service import MultimodalIntegrationService
from app.services.report_service import ReportService
from app.services.whatsapp_service import WhatsAppService, WhatsAppServiceError
from app.services.farm_guidance_service import FarmGuidanceService
from app.services.open_meteo_service import OpenMeteoService
from app.services.disease_labels import DISEASE_DISPLAY_NAMES

router = APIRouter()
logger = logging.getLogger("agriai.reports")


class FarmPlannerLocationRequest(BaseModel):
    latitude: float = Field(ge=-90, le=90)
    longitude: float = Field(ge=-180, le=180)
    crop: Optional[str] = None
    location_label: Optional[str] = Field(default=None, max_length=100)


class FarmPlannerLocationRequest(BaseModel):
    latitude: float = Field(ge=-90, le=90)
    longitude: float = Field(ge=-180, le=180)
    crop: Optional[str] = None

SUPPORTED_CROPS = [
    {
        "name": "Guava",
        "scientific_name": "Psidium guajava",
        "description": "High-value fruit crop vulnerable to Fungal Rust, Fungal Infection, Anthracnose, Algal Leaf Spot, and N/P/K/Mg deficiencies.",
        "diseases": [
            "Guava_Healthy",
            "Guava_algal_leaf_spot",
            "Guava_anthrecnose",
            "Guava_Fungal infection",
            "Guava_Magnesium",
            "Guava_Nitrogen",
            "Guava_phosphorus",
            "Guava_pottasium",
            "Guava_Rust_fungal",
        ],
        "optimal_ph_range": "5.5 - 7.5",
        "optimal_ec_range": "< 1800 µS/cm"
    },
    {
        "name": "Papaya",
        "scientific_name": "Carica papaya",
        "description": "Rapidly growing tropical fruit susceptible to Cercospora/Anthracnose, Bacterial Leaf Blight, Black Spot, Leaf Curl, Mosaic, and N/K/Mg deficiencies.",
        "diseases": [
            "Papaya_Healthy",
            "Papaya_Anthracnose _ Cercospora",
            "Papaya_Bacterial Leaf Spot",
            "Papaya_blackspot",
            "Papaya_Leaf_curl_viral_diseases",
            "Papaya_magnesiuam",
            "Papaya_Mosaic",
            "Papaya_Nitrogen",
            "Papaya_Pottasium",
        ],
        "optimal_ph_range": "6.0 - 7.0",
        "optimal_ec_range": "< 1500 µS/cm"
    },
    {
        "name": "Brinjal",
        "scientific_name": "Solanum melongena",
        "description": "Widely cultivated vegetable susceptible to Early Leaf Spot, Leaf Curl, Little Leaf, Mosaic, Wilt, Pest Damage, and N/K/Mg deficiencies.",
        "diseases": [
            "Brinjal_Healthy",
            "Brinjal_Early_Leaf_spot",
            "Brinjal_Eggplant Wilt Disease",
            "Brinjal_Leaf_curl",
            "Brinjal_Little_leaf",
            "Brinjal_Magnessium",
            "Brinjal_Mosaic",
            "Brinjal_Nitrogen",
            "Brinjal_pest_damage",
            "Brinjal_Pottasium",
        ],
        "optimal_ph_range": "6.0 - 6.8",
        "optimal_ec_range": "< 2000 µS/cm"
    },
    {
        "name": "Castor",
        "scientific_name": "Ricinus communis",
        "description": "Major commercial oilseed crop prone to Fusarium Wilt, Alternaria Leaf Spot/Blight, Bacterial Leaf Spot, Cercospora Leaf Spot, Pest Damage, and Potassium deficiency.",
        "diseases": [
            "Castor_Healthy",
            "Castor_Alternia Leaf Blight",
            "Castor_Bacterial Leaf Blight",
            "Castor_Cercospera Leaf Spot",
            "Castor_Peast_disease",
            "Castor_Pottassium",
            "Castor_Wilt",
        ],
        "optimal_ph_range": "5.5 - 7.0",
        "optimal_ec_range": "< 2000 µS/cm"
    },
    {
        "name": "Cumin",
        "scientific_name": "Cuminum cyminum",
        "description": "High-value cash spice crop vulnerable to Fusarium Wilt, Powdery Mildew, Alternaria Blight, and Insect Infestation.",
        "diseases": [
            "Cumin_Healthy",
            "Cumin_Alternatia Blight",
            "Cumin_insect_infection",
            "Cumin_Powdery_Mildew",
            "Cumin_Wilt",
        ],
        "optimal_ph_range": "6.8 - 8.2",
        "optimal_ec_range": "< 1600 µS/cm"
    }
]

def _crop_payload(crop: Dict[str, Any]) -> Dict[str, Any]:
    """Add readable names without changing classifier labels used by clients."""
    return {
        **crop,
        "disease_display_names": {
            label: DISEASE_DISPLAY_NAMES.get(label, label.replace("_", " "))
            for label in crop["diseases"]
        },
    }


def _report_farmer_context(current: Optional[tuple], db: Session) -> tuple[Optional[int], Dict[str, Any]]:
    if current is None:
        return None, {}

    target = current[0]
    identity = extract_user_identity(target)
    if isinstance(target, tuple) and len(target) == 2:
        profile = target[1]
    else:
        profile = db.get(FarmerProfile, identity.id)

    if profile is None:
        return identity.id, {}
    get_value = profile.get if isinstance(profile, dict) else lambda key: getattr(profile, key, None)
    fields = (
        "full_name",
        "village_city",
        "district",
        "state",
        "country",
        "farm_name",
        "crops_cultivated",
        "farm_size",
    )
    details = {
        field: get_value(field)
        for field in fields
        if get_value(field) is not None and str(get_value(field)).strip()
    }
    return identity.id, details


# ============================================================================
# 1. System Health & Metadata Endpoints
# ============================================================================

@router.get("/health", response_model=HealthResponse, tags=["System"])
def check_health():
    """Returns application health status, version, and project details."""
    return HealthResponse(
        status="healthy",
        version="1.0.0",
        project=settings.PROJECT_NAME
    )


@router.get("/crops", tags=["Agronomy"])
def list_crops():
    """Returns the list of 5 supported crops and their pathology profiles."""
    return {
        "status": "success",
        "total_crops": len(SUPPORTED_CROPS),
        "crops": [_crop_payload(crop) for crop in SUPPORTED_CROPS]
    }


@router.get("/farm/planner", tags=["Farm Planner"])
def get_farm_planner(
    crop: Optional[str] = Query(None, description="A crop already saved in the farmer profile"),
    current: tuple[Any, dict] = Depends(get_current_user),
    db: Session = Depends(get_db),
    guidance_service: FarmGuidanceService = Depends(get_farm_guidance_service),
    weather_service: OpenMeteoService = Depends(get_weather_service),
):
    """Returns the signed-in farmer's calendar, pest guide, and local forecast."""
    target = current[0]
    if isinstance(target, tuple) and len(target) == 2 and isinstance(target[0], dict):
        profile = target[1]
    else:
        identity = extract_user_identity(target)
        profile = db.get(FarmerProfile, identity.id)
    if profile is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="farmer_profile_missing")

    get_value = profile.get if isinstance(profile, dict) else lambda key: getattr(profile, key, None)
    result = guidance_service.build(
        crops=get_value("crops_cultivated"),
        language=get_value("preferred_language"),
        selected_crop=crop,
    )
    result["location"] = ", ".join(
        str(value).strip()
        for value in (get_value("village_city"), get_value("district"), get_value("state"), get_value("country"))
        if value and str(value).strip()
    )
    weather = weather_service.get_forecast(
        village=get_value("village_city"),
        district=get_value("district"),
        state=get_value("state"),
        country=get_value("country"),
        language=result["language"],
    )
    result["weather_status"] = weather["status"]
    result["weather"] = weather if weather["status"] == "available" else None
    result["weather_alerts"] = weather.get("alerts", [])
    result["weather_message"] = weather.get("message")
    return result


@router.post("/farm/planner", tags=["Farm Planner"])
def get_farm_planner_at_device_location(
    payload: FarmPlannerLocationRequest,
    current: tuple[Any, dict] = Depends(get_current_user),
    db: Session = Depends(get_db),
    guidance_service: FarmGuidanceService = Depends(get_farm_guidance_service),
    weather_service: OpenMeteoService = Depends(get_weather_service),
):
    """Returns the signed-in farmer's plan and approximate-location forecast."""
    target = current[0]
    if isinstance(target, tuple) and len(target) == 2 and isinstance(target[0], dict):
        profile = target[1]
    else:
        identity = extract_user_identity(target)
        profile = db.get(FarmerProfile, identity.id)
    if profile is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="farmer_profile_missing")

    get_value = profile.get if isinstance(profile, dict) else lambda key: getattr(profile, key, None)
    result = guidance_service.build(
        crops=get_value("crops_cultivated"),
        language=get_value("preferred_language"),
        selected_crop=payload.crop,
    )
    profile_location = ", ".join(
        str(value).strip()
        for value in (get_value("village_city"), get_value("district"), get_value("state"))
        if value and str(value).strip()
    )
    location = (payload.location_label or profile_location or "Current farm area").strip()[:100]
    result["location"] = location
    weather = weather_service.get_forecast(
        village=None,
        district=None,
        state=None,
        country=get_value("country"),
        language=result["language"],
        latitude=payload.latitude,
        longitude=payload.longitude,
        location_label=location,
    )
    result["weather_status"] = weather["status"]
    result["weather"] = weather if weather["status"] == "available" else None
    result["weather_alerts"] = weather.get("alerts", [])
    result["weather_message"] = weather.get("message")
    return result


@router.get("/models/status", response_model=ModelStatusResponse, tags=["System"])
def check_models_status(
    cnn: CNNLeafDiseaseService = Depends(get_cnn_service),
    soil: SoilHealthService = Depends(get_soil_service),
    fert: FertilizerMLModel = Depends(get_fertilizer_ml_service),
    kb: AgronomicKnowledgeBase = Depends(get_kb_service),
    db: Session = Depends(get_db)
):
    """Returns deployment status of all machine learning models and knowledge bases."""
    db_ok = False
    try:
        if is_mongo_connected():
            db_ok = True
        else:
            db.execute(text("SELECT 1"))
            db_ok = True
    except Exception:
        db_ok = False

    return ModelStatusResponse(
        cnn_model_loaded=bool(cnn.is_loaded),
        cnn_model_type="EfficientNetB0 SavedModel",
        cnn_architecture="EfficientNetB0 (96.86% Accuracy, 40 Classes)",
        soil_model_loaded=bool(soil.is_loaded),
        soil_model_features_count=len(soil.feature_columns),
        fertilizer_model_loaded=bool(fert.is_loaded),
        knowledge_base_records_count=len(kb.df_kb) if kb.df_kb is not None else 0,
        database_connected=db_ok
    )


# ============================================================================
# 2. Leaf Disease Prediction Endpoint
# ============================================================================

@router.post("/disease/predict", response_model=LeafDiseasePredictionResponse, tags=["Leaf Vision"])
async def predict_leaf_disease(
    image: UploadFile = File(..., description="Leaf image file (JPEG/PNG)"),
    crop: Optional[str] = Form(None, description="Optional target crop hint"),
    cnn: CNNLeafDiseaseService = Depends(get_cnn_service),
    repo: BaseDiagnosisRepository = Depends(get_diagnosis_repo),
    report_svc: ReportService = Depends(get_report_service),
    current: Optional[tuple] = Depends(get_optional_current_user),
    db: Session = Depends(get_db),
):
    """
    Analyzes an uploaded leaf image using the EfficientNetB0 SavedModel.
    Generates diagnosis, confidence score, top-3 candidates, and Grad-CAM saliency overlay.
    """
    if not (image.content_type or "").startswith("image/"):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Invalid file type: {image.content_type}. Please upload an image file."
        )

    # Save incoming image to uploads directory
    file_ext = Path(image.filename or "leaf.jpg").suffix or ".jpg"
    unique_filename = f"leaf_{uuid.uuid4().hex[:12]}{file_ext}"
    image_path = settings.UPLOADS_DIR / unique_filename

    try:
        contents = await image.read()
        with open(image_path, "wb") as f:
            f.write(contents)
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Failed to save uploaded image: {str(e)}"
        )

    # Run inference and generate Grad-CAM
    try:
        result = cnn.predict(image_path, save_gradcam_dir=settings.UPLOADS_DIR)
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Inference error: {str(e)}"
        )

    pred_class = result["predicted_class"]
    detected_crop = pred_class.split("_")[0].capitalize() if "_" in pred_class else (crop or "Unknown")

    top3_list = [
        TopPrediction(crop_class=item["class"], confidence=item["confidence"])
        for item in result.get("top_3_predictions", [])
    ]

    gradcam_filename = result.get("gradcam_filename")
    image_url = f"/uploads/{unique_filename}"
    gradcam_url = f"/uploads/{gradcam_filename}" if gradcam_filename else None

    # Persist captured testing data and images
    sample_id = f"SMP-{uuid.uuid4().hex[:8].upper()}"
    user_id, farmer_details = _report_farmer_context(current, db)
    record_data = {
        "sample_id": sample_id,
        "crop": crop.capitalize() if crop else detected_crop,
        "diagnosis_type": "leaf_only",
        "is_paired_sample": False,
        "image_filename": unique_filename,
        "image_url": image_url,
        "leaf_disease": pred_class,
        "leaf_confidence": result["confidence"],
        "top_3_predictions": [t.model_dump() for t in top3_list],
        "gradcam_filename": gradcam_filename,
        "gradcam_url": gradcam_url,
        "agronomic_summary": f"Leaf vision diagnosis: {pred_class} with {result['confidence']}% confidence.",
        "overall_risk_level": "High" if "healthy" not in pred_class.lower() else "Low",
        "report_pdf_filename": f"report_{sample_id}.pdf",
        "user_id": user_id,
        "farmer_details": farmer_details,
    }
    pdf_filename = f"report_{sample_id}.pdf"
    try:
        report_svc.generate_pdf_report(record_data, output_filename=pdf_filename)
        record_data["report_pdf_filename"] = pdf_filename
    except Exception as e:
        logger.warning("Leaf PDF pre-generation note: %s", e)
        record_data["report_pdf_filename"] = None

    try:
        repo.create(record_data)
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="Leaf diagnosis completed, but could not be saved to history."
        ) from e

    return LeafDiseasePredictionResponse(
        sample_id=sample_id,
        crop=crop.capitalize() if crop else detected_crop,
        predicted_class=pred_class,
        confidence=result["confidence"],
        top_3_predictions=top3_list,
        image_url=image_url,
        gradcam_url=gradcam_url,
        gradcam_base64=result.get("gradcam_base64")
    )


# ============================================================================
# 3. Soil Health Prediction Endpoint
# ============================================================================

@router.post("/soil/predict", response_model=SoilPredictionResponse, tags=["Soil Health"])
def predict_soil_health(
    request: SoilPredictionRequest,
    soil: SoilHealthService = Depends(get_soil_service),
    repo: BaseDiagnosisRepository = Depends(get_diagnosis_repo),
    report_svc: ReportService = Depends(get_report_service),
    current: Optional[tuple] = Depends(get_optional_current_user),
    db: Session = Depends(get_db),
):
    """
    Evaluates soil physicochemical and spectral sensor parameters using XGBoost.
    Returns Healthy/Unhealthy classification, healthy probability, and top SHAP feature impacts.
    """
    crop_name = request.crop.strip().capitalize()
    readings_dict = request.soil_readings.model_dump(by_alias=True)

    try:
        result = soil.predict(crop_name, readings_dict)
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Soil inference error: {str(e)}"
        )

    shap_features = [
        ShapFeatureImpact(
            feature=sf["feature"],
            shap_value=sf["shap_value"],
            measured_value=sf["measured_value"],
            direction=sf["direction"]
        )
        for sf in result.get("top_shap_features", [])
    ]

    # Persist soil testing data
    sample_id = f"SMP-{uuid.uuid4().hex[:8].upper()}"
    user_id, farmer_details = _report_farmer_context(current, db)
    record_data = {
        "sample_id": sample_id,
        "crop": crop_name,
        "diagnosis_type": "soil_only",
        "is_paired_sample": False,
        "soil_status": result["status"],
        "soil_confidence": result["confidence"],
        "soil_p_healthy": result["p_healthy"],
        "soil_readings": readings_dict,
        "soil_shap_features": [sf.model_dump() for sf in shap_features],
        "agronomic_summary": (
            f"Soil health evaluation for {crop_name}: Inconclusive. "
            f"Measurements outside model training range: "
            f"{', '.join(result['out_of_training_range'])}. Confirm with a soil lab."
            if result["status"] == "Inconclusive"
            else f"Soil health evaluation for {crop_name}: {result['status']} ({result['confidence']}% confidence)."
        ),
        "overall_risk_level": (
            "Moderate"
            if result["status"] == "Inconclusive"
            else ("Low" if result["status"] == "Healthy" else "High")
        ),
        "report_pdf_filename": f"report_{sample_id}.pdf",
        "user_id": user_id,
        "farmer_details": farmer_details,
    }
    pdf_filename = f"report_{sample_id}.pdf"
    try:
        report_svc.generate_pdf_report(record_data, output_filename=pdf_filename)
        record_data["report_pdf_filename"] = pdf_filename
    except Exception as e:
        logger.warning("Soil PDF pre-generation note: %s", e)
        record_data["report_pdf_filename"] = None

    try:
        repo.create(record_data)
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="Soil diagnosis completed, but could not be saved to history."
        ) from e

    return SoilPredictionResponse(
        sample_id=sample_id,
        crop=result["crop"],
        status=result["status"],
        p_healthy=result["p_healthy"],
        confidence=result["confidence"],
        out_of_training_range=result["out_of_training_range"],
        top_shap_features=shap_features
    )


# ============================================================================
# 4. Multimodal Integration & Decision Engine Endpoint
# ============================================================================

@router.post("/integration/analyze", response_model=IntegratedAnalysisResponse, tags=["Multimodal Engine"])
async def analyze_multimodal(
    request: Request,
    crop: Optional[str] = Form(None),
    is_paired_sample: bool = Form(True),
    image: Optional[UploadFile] = File(None),
    soil_readings: Optional[str] = Form(None),
    cnn: CNNLeafDiseaseService = Depends(get_cnn_service),
    soil: SoilHealthService = Depends(get_soil_service),
    integration: MultimodalIntegrationService = Depends(get_integration_service),
    report_svc: ReportService = Depends(get_report_service),
    current: Optional[tuple] = Depends(get_optional_current_user),
    db: Session = Depends(get_db)
):
    """
    Comprehensive multimodal diagnostic endpoint. Accepts multipart/form-data
    (leaf image file + soil JSON) OR application/json payload.
    Synthesizes vision, soil, agronomic rules, and fertilizer models into an actionable advisory,
    generates a downloadable PDF report, and archives the record to the database.
    """
    content_type = request.headers.get("content-type", "")
    sample_id = f"SMP-{uuid.uuid4().hex[:8].upper()}"

    # Handle JSON request body fallback
    if "application/json" in content_type:
        try:
            body = await request.json()
        except Exception:
            raise HTTPException(status_code=400, detail="Invalid JSON body")

        crop_val = body.get("crop", "Guava")
        is_paired = body.get("is_paired_sample", True)
        soil_dict = body.get("soil_readings", {})
        leaf_res = body.get("leaf_diagnosis")
        image_fn = None
        gradcam_fn = None
    else:
        # Multipart form processing
        crop_val = crop if crop else "Guava"
        is_paired = is_paired_sample
        soil_dict = {}
        if soil_readings:
            try:
                soil_dict = json.loads(soil_readings)
            except Exception:
                soil_dict = {}

        # Leaf vision inference if image provided
        leaf_res = None
        image_fn = None
        gradcam_fn = None

        if image and image.filename:
            file_ext = Path(image.filename).suffix or ".jpg"
            image_fn = f"leaf_{uuid.uuid4().hex[:12]}{file_ext}"
            saved_img_path = settings.UPLOADS_DIR / image_fn
            contents = await image.read()
            with open(saved_img_path, "wb") as f:
                f.write(contents)

            # Predict leaf disease
            cnn_pred = cnn.predict(saved_img_path, save_gradcam_dir=settings.UPLOADS_DIR)
            gradcam_fn = cnn_pred.get("gradcam_filename")
            leaf_res = {
                "predicted_class": cnn_pred["predicted_class"],
                "confidence": cnn_pred["confidence"],
                "top_3_predictions": cnn_pred["top_3_predictions"],
                "gradcam_filename": gradcam_fn,
                "image_filename": image_fn
            }

    # Soil health prediction if soil readings provided
    soil_res = None
    if soil_dict:
        soil_res = soil.predict(crop_val, soil_dict)

    # Multimodal Synthesis
    synthesis = integration.synthesize(
        crop=crop_val,
        cnn_result=leaf_res,
        soil_health_result=soil_res,
        raw_soil_readings=soil_dict,
        is_paired_sample=is_paired
    )

    # Determine diagnosis type
    diag_type = "integrated"
    if leaf_res and not soil_res:
        diag_type = "leaf_only"
    elif soil_res and not leaf_res:
        diag_type = "soil_only"

    # Persist record in MongoDB Atlas (or fallback SQLite)
    repo = get_diagnosis_repo(db)
    user_id, farmer_details = _report_farmer_context(current, db)
    record_data = {
        "sample_id": sample_id,
        "crop": crop_val.capitalize(),
        "diagnosis_type": diag_type,
        "is_paired_sample": is_paired,
        "image_filename": image_fn or (leaf_res.get("image_filename") if leaf_res else None),
        "leaf_disease": leaf_res.get("predicted_class") if leaf_res else None,
        "leaf_confidence": leaf_res.get("confidence") if leaf_res else None,
        "top_3_predictions": leaf_res.get("top_3_predictions", []) if leaf_res else [],
        "gradcam_filename": gradcam_fn or (leaf_res.get("gradcam_filename") if leaf_res else None),
        "soil_status": soil_res.get("status") if soil_res else None,
        "soil_confidence": soil_res.get("confidence") if soil_res else None,
        "soil_p_healthy": soil_res.get("p_healthy") if soil_res else None,
        "soil_readings": soil_dict,
        "soil_shap_features": soil_res.get("top_shap_features", []) if soil_res else [],
        "overall_risk_level": synthesis["overall_risk_level"],
        "fertilizer_prescriptions": synthesis["fertilizer_prescriptions"],
        "plant_protection_advisory": synthesis["plant_protection_advisory"],
        "agronomic_summary": synthesis["agronomic_summary"],
        "warnings": synthesis["warnings"],
        "report_pdf_filename": f"report_{sample_id}.pdf",
        "user_id": user_id,
        "farmer_details": farmer_details,
    }

    # Generate PDF Report
    pdf_filename = f"report_{sample_id}.pdf"
    try:
        report_svc.generate_pdf_report(record_data, output_filename=pdf_filename)
        record_data["report_pdf_filename"] = pdf_filename
    except Exception as e:
        print(f"PDF generation note: {e}")
        record_data["report_pdf_filename"] = None

    saved_record = repo.create(record_data)

    # Build Pydantic response
    fert_prescriptions = [
        FertilizerPrescription(
            prescription_type=fp["prescription_type"],
            recommended_chemical=fp["recommended_chemical"],
            dosage=fp["dosage"],
            advisory=fp["advisory"],
            reason=fp["reason"]
        )
        for fp in synthesis["fertilizer_prescriptions"]
    ]

    plant_advisories = [
        PlantProtectionAdvisory(
            target_condition=pa["target_condition"],
            recommended_protection=pa["recommended_protection"],
            dosage=pa["dosage"],
            farmer_advisory=pa["farmer_advisory"],
            urgency=pa["urgency"]
        )
        for pa in synthesis["plant_protection_advisory"]
    ]

    report_url = f"/api/reports/{saved_record['id']}" if record_data.get("report_pdf_filename") else None

    return IntegratedAnalysisResponse(
        sample_id=sample_id,
        crop=crop_val.capitalize(),
        is_paired_sample=is_paired,
        overall_risk_level=synthesis["overall_risk_level"],
        leaf_diagnosis=leaf_res,
        soil_diagnosis=soil_res,
        fertilizer_prescriptions=fert_prescriptions,
        plant_protection_advisory=plant_advisories,
        agronomic_summary=synthesis["agronomic_summary"],
        warnings=synthesis["warnings"],
        report_url=report_url
    )


# ============================================================================
# 5. Recommendation Query Endpoint
# ============================================================================

@router.post("/recommendations/generate", tags=["Recommendations"])
def generate_recommendations(
    request: RecommendationRequest,
    kb: AgronomicKnowledgeBase = Depends(get_kb_service),
    fert_ml: FertilizerMLModel = Depends(get_fertilizer_ml_service)
):
    """
    Generates targeted prescriptions by querying the 122-rule Agronomic Knowledge Base
    and evaluating ML intervention classifier for given crop, condition, or soil parameters.
    """
    crop = request.crop.strip().capitalize()
    cond = request.condition_or_parameter.strip()
    level = request.parameter_level

    # Query Knowledge base rules
    kb_prescriptions = kb.query_prescription(crop, cond, level=level)

    # If soil readings provided, evaluate nutrient thresholds
    soil_nutrient_deficiencies = []
    if request.soil_readings:
        soil_nutrient_deficiencies = kb.evaluate_nutrient_thresholds(crop, request.soil_readings)

    # ML model prediction if applicable
    ml_prediction = None
    if fert_ml.is_loaded:
        ml_prediction = fert_ml.predict(
            crop=crop,
            etiology_type="Biotic" if any(w in cond.lower() for w in ["canker", "rust", "spot", "blight", "wilt"]) else "Abiotic",
            parameter=cond,
            level=level or "Low"
        )

    return {
        "crop": crop,
        "query_condition": cond,
        "parameter_level": level,
        "prescriptions": kb_prescriptions,
        "nutrient_threshold_evaluations": soil_nutrient_deficiencies,
        "ml_model_prediction": ml_prediction
    }


# ============================================================================
# 6. Historical Records & Persistence Endpoints
# ============================================================================

@router.get("/history", tags=["History"])
def list_history(
    skip: int = Query(0, ge=0),
    limit: int = Query(50, ge=1, le=200),
    crop: Optional[str] = Query(None),
    db: Session = Depends(get_db)
):
    """Retrieves chronological list of historical diagnosis records from MongoDB Atlas / SQLite."""
    repo = get_diagnosis_repo(db)
    records = repo.list_all(skip=skip, limit=limit, crop=crop)
    return {
        "status": "success",
        "count": len(records),
        "skip": skip,
        "limit": limit,
        "records": records
    }


@router.get("/history/{record_id}", tags=["History"])
def get_history_detail(
    record_id: str,
    db: Session = Depends(get_db)
):
    """Retrieves comprehensive details of a single diagnosis record by id or sample_id."""
    repo = get_diagnosis_repo(db)
    record = None
    if record_id.isdigit():
        record = repo.get_by_id(int(record_id))
    if not record:
        record = repo.get_by_sample_id(record_id)

    if not record:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Diagnosis record '{record_id}' not found."
        )

    return record


@router.post("/history/mark-viewed", tags=["History"])
def mark_all_history_viewed(
    db: Session = Depends(get_db)
):
    """Marks all unseen diagnosis records as viewed."""
    repo = get_diagnosis_repo(db)
    updated_count = repo.mark_all_viewed()
    return {"status": "success", "marked_viewed": updated_count}


@router.patch("/history/{record_id}/viewed", tags=["History"])
def mark_single_history_viewed(
    record_id: int,
    db: Session = Depends(get_db)
):
    """Marks a specific diagnosis record as viewed."""
    repo = get_diagnosis_repo(db)
    success = repo.mark_as_viewed(record_id)
    if not success:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Diagnosis record '{record_id}' not found."
        )
    return {"status": "success", "id": record_id, "is_viewed": True}


@router.patch("/history/{record_id}/rename", tags=["History"])
def rename_history_record(
    record_id: str,
    payload: Dict[str, Any],
    db: Session = Depends(get_db)
):
    """Renames a diagnosis record (leaf, soil, or integrated) with a farmer-friendly label."""
    custom_name = str(payload.get("custom_name", "")).strip()
    repo = get_diagnosis_repo(db)
    updated = repo.rename(record_id, custom_name)
    if not updated:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Diagnosis record '{record_id}' not found."
        )
    return {"status": "success", "record": updated}


@router.delete("/history/{record_id}", tags=["History"])
def delete_history_record(
    record_id: int,
    db: Session = Depends(get_db)
):
    """Deletes a diagnosis record by ID."""
    repo = get_diagnosis_repo(db)
    success = repo.delete(record_id)
    if not success:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Diagnosis record '{record_id}' not found."
        )
    return {"message": "Record deleted successfully", "id": record_id}


# ============================================================================
# 7. PDF Report Generation & Download Endpoint
# ============================================================================

@router.get("/reports/mine", tags=["Reports"])
def list_my_reports(
    current: tuple[Any, dict] = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Lists only downloadable diagnostic reports created by the signed-in farmer."""
    identity = extract_user_identity(current[0])
    records = get_diagnosis_repo(db).list_reports_for_user(identity.id)
    return {"status": "success", "count": len(records), "records": records}


@router.get("/reports/{record_id}", tags=["Reports"])
def download_pdf_report(
    record_id: str,
    current: Optional[tuple] = Depends(get_optional_current_user),
    db: Session = Depends(get_db),
    report_svc: ReportService = Depends(get_report_service)
):
    """
    Downloads or streams the generated PDF report for a given diagnosis ID or sample ID.
    If the PDF does not exist on disk, it is dynamically generated from the archived record.
    """
    repo = get_diagnosis_repo(db)
    record = None
    if record_id.isdigit():
        record = repo.get_report_by_id(int(record_id))
    if not record:
        record = repo.get_report_by_sample_id(record_id)

    if not record:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Diagnosis record '{record_id}' not found."
        )
    if record.get("user_id") is not None:
        if current is None or extract_user_identity(current[0]).id != int(record["user_id"]):
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail=f"Diagnosis record '{record_id}' not found."
            )

    pdf_filename = record.get("report_pdf_filename") or f"report_{record.get('sample_id')}.pdf"
    pdf_path = settings.REPORTS_DIR / pdf_filename

    # If file doesn't exist, generate it now
    if not pdf_path.exists():
        try:
            pdf_path = report_svc.generate_pdf_report(record, output_filename=pdf_filename)
        except Exception as e:
            raise HTTPException(
                status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
                detail=f"Failed to generate PDF report: {str(e)}"
            )

    return FileResponse(
        path=str(pdf_path),
        media_type="application/pdf",
        filename=pdf_filename,
        content_disposition_type="inline"
    )


@router.post("/reports/{record_id}/whatsapp", tags=["Reports"])
def whatsapp_pdf_report(
    record_id: str,
    current: tuple[Any, dict] = Depends(get_current_user),
    db: Session = Depends(get_db),
    report_svc: ReportService = Depends(get_report_service),
    whatsapp_service: WhatsAppService = Depends(get_whatsapp_service),
):
    """Uploads an owned diagnostic PDF directly to Meta and sends it to WhatsApp."""
    identity = extract_user_identity(current[0])
    repo = get_diagnosis_repo(db)
    record = repo.get_report_by_id(int(record_id)) if record_id.isdigit() else None
    if not record:
        record = repo.get_report_by_sample_id(record_id)
    if not record or str(record.get("user_id")) != str(identity.id):
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="report_not_found")

    farmer_details = _report_farmer_context(current, db)[1]
    if not farmer_details.get("whatsapp_opt_in"):
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="whatsapp_consent_required")
    mobile_number = farmer_details.get("mobile_number")
    if not mobile_number:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="whatsapp_number_missing")
    if not whatsapp_service.is_configured:
        raise HTTPException(status_code=status.HTTP_503_SERVICE_UNAVAILABLE, detail="whatsapp_service_not_configured")

    pdf_filename = record.get("report_pdf_filename") or f"report_{record.get('sample_id')}.pdf"
    if Path(pdf_filename).name != pdf_filename or not pdf_filename.lower().endswith(".pdf"):
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="report_not_found")
    reports_root = settings.REPORTS_DIR.resolve()
    pdf_path = (reports_root / pdf_filename).resolve()
    try:
        pdf_path.relative_to(reports_root)
    except ValueError:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="report_not_found")

    if not pdf_path.is_file():
        try:
            pdf_path = report_svc.generate_pdf_report(record, output_filename=pdf_filename).resolve()
            pdf_path.relative_to(reports_root)
        except Exception as error:
            raise HTTPException(status_code=status.HTTP_500_INTERNAL_SERVER_ERROR, detail="report_generation_failed") from error
    if not pdf_path.is_file() or pdf_path.stat().st_size <= 0 or pdf_path.stat().st_size > 16 * 1024 * 1024:
        raise HTTPException(status_code=status.HTTP_413_REQUEST_ENTITY_TOO_LARGE, detail="report_media_size_invalid")

    try:
        whatsapp_service.send_report_pdf(
            recipient=mobile_number,
            farmer_name=farmer_details.get("full_name", "Farmer"),
            sample_id=str(record.get("sample_id", record_id)),
            pdf_filename=pdf_filename,
            pdf_bytes=pdf_path.read_bytes(),
            preferred_language=farmer_details.get("preferred_language", "en"),
        )
    except WhatsAppServiceError as error:
        logger.exception("Could not deliver a farmer diagnostic WhatsApp report.")
        raise HTTPException(status_code=status.HTTP_503_SERVICE_UNAVAILABLE, detail="whatsapp_delivery_failed") from error
    except OSError as error:
        raise HTTPException(status_code=status.HTTP_500_INTERNAL_SERVER_ERROR, detail="report_read_failed") from error

    return {"status": "sent"}
