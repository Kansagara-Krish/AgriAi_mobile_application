from abc import ABC, abstractmethod
from typing import List, Optional, Dict, Any
from sqlalchemy.orm import Session
from app.utils.json_utils import dumps_json
from app.models.db_models import DiagnosisRecord

class BaseDiagnosisRepository(ABC):
    """
    Abstract repository interface for persistence.
    Enables plug-and-play migration to MongoDB Atlas in the future
    without altering any service or API logic.
    """

    @abstractmethod
    def create(self, diagnosis_data: Dict[str, Any]) -> Dict[str, Any]:
        pass

    @abstractmethod
    def get_by_id(self, record_id: int) -> Optional[Dict[str, Any]]:
        pass

    @abstractmethod
    def get_by_sample_id(self, sample_id: str) -> Optional[Dict[str, Any]]:
        pass

    @abstractmethod
    def get_report_by_id(self, record_id: int) -> Optional[Dict[str, Any]]:
        pass

    @abstractmethod
    def get_report_by_sample_id(self, sample_id: str) -> Optional[Dict[str, Any]]:
        pass

    @abstractmethod
    def list_all(self, skip: int = 0, limit: int = 50, crop: Optional[str] = None) -> List[Dict[str, Any]]:
        pass

    @abstractmethod
    def list_reports_for_user(self, user_id: int) -> List[Dict[str, Any]]:
        pass

    @abstractmethod
    def delete(self, record_id: int) -> bool:
        pass

    @abstractmethod
    def mark_all_viewed(self) -> int:
        pass

    @abstractmethod
    def mark_as_viewed(self, record_id: int) -> bool:
        pass

    @abstractmethod
    def rename(self, record_id: str, custom_name: Optional[str]) -> Optional[Dict[str, Any]]:
        pass


class SqliteDiagnosisRepository(BaseDiagnosisRepository):
    """
    SQLite implementation of the diagnosis repository.
    """

    def __init__(self, db: Session):
        self.db = db

    def create(self, data: Dict[str, Any]) -> Dict[str, Any]:
        record = DiagnosisRecord(
            sample_id=data.get("sample_id"),
            crop=data.get("crop"),
            diagnosis_type=data.get("diagnosis_type", "integrated"),
            is_paired_sample=data.get("is_paired_sample", True),
            image_filename=data.get("image_filename"),
            leaf_disease=data.get("leaf_disease"),
            leaf_confidence=data.get("leaf_confidence"),
            top_3_predictions_json=dumps_json(data.get("top_3_predictions", [])),
            gradcam_filename=data.get("gradcam_filename"),
            soil_status=data.get("soil_status"),
            soil_confidence=data.get("soil_confidence"),
            soil_p_healthy=data.get("soil_p_healthy"),
            soil_readings_json=dumps_json(data.get("soil_readings", {})),
            soil_shap_json=dumps_json(data.get("soil_shap_features", [])),
            overall_risk_level=data.get("overall_risk_level"),
            fertilizer_prescriptions_json=dumps_json(data.get("fertilizer_prescriptions", [])),
            plant_protection_advisory_json=dumps_json(data.get("plant_protection_advisory", [])),
            agronomic_summary=data.get("agronomic_summary"),
            warnings_json=dumps_json(data.get("warnings", [])),
            report_pdf_filename=data.get("report_pdf_filename"),
            farmer_details_json=dumps_json(data.get("farmer_details", {})),
            user_id=data.get("user_id")
        )
        self.db.add(record)
        self.db.commit()
        self.db.refresh(record)
        return record.to_dict()

    def get_by_id(self, record_id: int) -> Optional[Dict[str, Any]]:
        record = self.db.query(DiagnosisRecord).filter(DiagnosisRecord.id == record_id).first()
        return record.to_dict() if record else None

    def get_by_sample_id(self, sample_id: str) -> Optional[Dict[str, Any]]:
        record = self.db.query(DiagnosisRecord).filter(DiagnosisRecord.sample_id == sample_id).first()
        return record.to_dict() if record else None

    def get_report_by_id(self, record_id: int) -> Optional[Dict[str, Any]]:
        record = self.db.query(DiagnosisRecord).filter(DiagnosisRecord.id == record_id).first()
        return record.to_dict(include_private=True) if record else None

    def get_report_by_sample_id(self, sample_id: str) -> Optional[Dict[str, Any]]:
        record = self.db.query(DiagnosisRecord).filter(DiagnosisRecord.sample_id == sample_id).first()
        return record.to_dict(include_private=True) if record else None

    def list_all(self, skip: int = 0, limit: int = 50, crop: Optional[str] = None) -> List[Dict[str, Any]]:
        query = self.db.query(DiagnosisRecord)
        if crop:
            query = query.filter(DiagnosisRecord.crop.ilike(crop.strip()))
        records = query.order_by(DiagnosisRecord.timestamp.desc()).offset(skip).limit(limit).all()
        return [r.to_dict() for r in records]

    def list_reports_for_user(self, user_id: int) -> List[Dict[str, Any]]:
        records = (
            self.db.query(DiagnosisRecord)
            .filter(
                DiagnosisRecord.user_id == user_id,
                DiagnosisRecord.report_pdf_filename.isnot(None),
            )
            .order_by(DiagnosisRecord.timestamp.desc())
            .all()
        )
        return [record.to_dict() for record in records]

    def delete(self, record_id: int) -> bool:
        record = self.db.query(DiagnosisRecord).filter(DiagnosisRecord.id == record_id).first()
        if not record:
            return False
        self.db.delete(record)
        self.db.commit()
        return True

    def mark_all_viewed(self) -> int:
        updated = self.db.query(DiagnosisRecord).filter(DiagnosisRecord.is_viewed == False).update(
            {"is_viewed": True}, synchronize_session="fetch"
        )
        self.db.commit()
        return updated

    def mark_as_viewed(self, record_id: int) -> bool:
        record = self.db.query(DiagnosisRecord).filter(DiagnosisRecord.id == record_id).first()
        if not record:
            return False
        record.is_viewed = True
        self.db.commit()
        return True

    def rename(self, record_id: str, custom_name: Optional[str]) -> Optional[Dict[str, Any]]:
        record = None
        if str(record_id).isdigit():
            record = self.db.query(DiagnosisRecord).filter(DiagnosisRecord.id == int(record_id)).first()
        if not record:
            record = self.db.query(DiagnosisRecord).filter(DiagnosisRecord.sample_id == str(record_id)).first()
        if not record:
            return None
        cleaned = custom_name.strip()[:120] if custom_name else None
        record.custom_name = cleaned if cleaned else None
        self.db.commit()
        self.db.refresh(record)
        return record.to_dict()
