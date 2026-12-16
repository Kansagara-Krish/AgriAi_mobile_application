import datetime
import uuid
from typing import Dict, Any, List, Optional
from pymongo.database import Database
from app.database.repository import BaseDiagnosisRepository
from app.utils.json_utils import sanitize_json_value


class MongoDiagnosisRepository(BaseDiagnosisRepository):
    """
    MongoDB Atlas implementation of the diagnosis repository.
    Enables cloud persistence for leaf disease, soil health, and multimodal records.
    """

    def __init__(self, db: Database):
        self.db = db
        self.collection = db["diagnosis_records"]
        self.counters = db["counters"]

    def _get_next_id(self) -> int:
        last_rec = self.collection.find_one(sort=[("id", -1)])
        current_max = int(last_rec.get("id", 0)) if last_rec and isinstance(last_rec.get("id"), (int, float)) else 0
        self.counters.find_one_and_update(
            {"_id": "diagnosis_id"},
            {"$max": {"seq": current_max}},
            upsert=True
        )
        doc = self.counters.find_one_and_update(
            {"_id": "diagnosis_id"},
            {"$inc": {"seq": 1}},
            upsert=True,
            return_document=True
        )
        return int(doc["seq"])

    def _sanitize(
        self,
        doc: Optional[Dict[str, Any]],
        include_private: bool = False,
    ) -> Optional[Dict[str, Any]]:
        if not doc:
            return None
        res = dict(doc)
        if "_id" in res:
            res["_id"] = str(res["_id"])
        if "timestamp" in res and isinstance(res["timestamp"], datetime.datetime):
            res["timestamp"] = res["timestamp"].isoformat()
        if not include_private:
            res.pop("user_id", None)
            res.pop("farmer_details", None)
        return sanitize_json_value(res)

    def create(self, data: Dict[str, Any]) -> Dict[str, Any]:
        record_id = self._get_next_id()
        sample_id = data.get("sample_id") or f"SMP-{uuid.uuid4().hex[:8].upper()}"
        ts = data.get("timestamp")
        if isinstance(ts, str):
            try:
                ts = datetime.datetime.fromisoformat(ts)
            except Exception:
                ts = datetime.datetime.utcnow()
        elif not isinstance(ts, datetime.datetime):
            ts = datetime.datetime.utcnow()

        image_filename = data.get("image_filename")
        gradcam_filename = data.get("gradcam_filename")

        record = {
            "id": record_id,
            "sample_id": sample_id,
            "timestamp": ts,
            "crop": data.get("crop", "Unknown"),
            "diagnosis_type": data.get("diagnosis_type", "integrated"),
            "is_paired_sample": data.get("is_paired_sample", True),
            "image_filename": image_filename,
            "image_url": f"/uploads/{image_filename}" if image_filename else None,
            "leaf_disease": data.get("leaf_disease"),
            "leaf_confidence": data.get("leaf_confidence"),
            "top_3_predictions": data.get("top_3_predictions", []),
            "gradcam_filename": gradcam_filename,
            "gradcam_url": f"/uploads/{gradcam_filename}" if gradcam_filename else None,
            "soil_status": data.get("soil_status"),
            "soil_confidence": data.get("soil_confidence"),
            "soil_p_healthy": data.get("soil_p_healthy"),
            "soil_readings": data.get("soil_readings", {}),
            "soil_shap_features": data.get("soil_shap_features", []),
            "overall_risk_level": data.get("overall_risk_level", "Low"),
            "fertilizer_prescriptions": data.get("fertilizer_prescriptions", []),
            "plant_protection_advisory": data.get("plant_protection_advisory", []),
            "agronomic_summary": data.get("agronomic_summary"),
            "warnings": data.get("warnings", []),
            "report_pdf_filename": data.get("report_pdf_filename"),
            "farmer_details": data.get("farmer_details", {}),
            "is_viewed": bool(data.get("is_viewed", False)),
            "user_id": data.get("user_id")
        }

        record = sanitize_json_value(record)
        self.collection.replace_one({"sample_id": sample_id}, record, upsert=True)
        return self._sanitize(record)

    def get_by_id(self, record_id: int | str) -> Optional[Dict[str, Any]]:
        # Try numeric ID first
        query: Dict[str, Any]
        if isinstance(record_id, int) or (isinstance(record_id, str) and record_id.isdigit()):
            query = {"$or": [{"id": int(record_id)}, {"sample_id": str(record_id)}]}
        else:
            query = {"sample_id": str(record_id)}
        doc = self.collection.find_one(query)
        return self._sanitize(doc)

    def get_by_sample_id(self, sample_id: str) -> Optional[Dict[str, Any]]:
        doc = self.collection.find_one({"sample_id": sample_id})
        return self._sanitize(doc)

    def get_report_by_id(self, record_id: int) -> Optional[Dict[str, Any]]:
        doc = self.collection.find_one({"id": int(record_id)})
        return self._sanitize(doc, include_private=True)

    def get_report_by_sample_id(self, sample_id: str) -> Optional[Dict[str, Any]]:
        doc = self.collection.find_one({"sample_id": sample_id})
        return self._sanitize(doc, include_private=True)

    def list_all(self, skip: int = 0, limit: int = 50, crop: Optional[str] = None) -> List[Dict[str, Any]]:
        query = {}
        if crop:
            import re
            query["crop"] = re.compile(f"^{re.escape(crop.strip())}$", re.IGNORECASE)
        cursor = self.collection.find(query).sort("timestamp", -1).skip(skip).limit(limit)
        return [self._sanitize(doc) for doc in cursor if doc]

    def list_reports_for_user(self, user_id: int) -> List[Dict[str, Any]]:
        cursor = self.collection.find(
            {"user_id": user_id, "report_pdf_filename": {"$ne": None}}
        ).sort("timestamp", -1)
        return [self._sanitize(doc) for doc in cursor if doc]

    def delete(self, record_id: int | str) -> bool:
        if isinstance(record_id, int) or (isinstance(record_id, str) and record_id.isdigit()):
            query = {"$or": [{"id": int(record_id)}, {"sample_id": str(record_id)}]}
        else:
            query = {"sample_id": str(record_id)}
        res = self.collection.delete_one(query)
        return res.deleted_count > 0

    def mark_all_viewed(self) -> int:
        res = self.collection.update_many({"is_viewed": False}, {"$set": {"is_viewed": True}})
        return res.modified_count

    def mark_as_viewed(self, record_id: int | str) -> bool:
        if isinstance(record_id, int) or (isinstance(record_id, str) and record_id.isdigit()):
            query = {"$or": [{"id": int(record_id)}, {"sample_id": str(record_id)}]}
        else:
            query = {"sample_id": str(record_id)}
        res = self.collection.update_one(query, {"$set": {"is_viewed": True}})
        return res.modified_count > 0

    def rename(self, record_id: str, custom_name: Optional[str]) -> Optional[Dict[str, Any]]:
        if isinstance(record_id, int) or (isinstance(record_id, str) and record_id.isdigit()):
            query = {"$or": [{"id": int(record_id)}, {"sample_id": str(record_id)}]}
        else:
            query = {"sample_id": str(record_id)}
        cleaned = custom_name.strip()[:120] if custom_name else None
        self.collection.update_one(query, {"$set": {"custom_name": cleaned if cleaned else None}})
        doc = self.collection.find_one(query)
        return self._sanitize(doc)
