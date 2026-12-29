import logging
import time
from typing import Optional
import pymongo
from pymongo.database import Database
from pymongo.errors import DuplicateKeyError
from app.core.config import settings

logger = logging.getLogger("agriai.mongo")

_mongo_client: Optional[pymongo.MongoClient] = None
_mongo_db: Optional[Database] = None
_last_mongo_failure_ts: float = 0.0
_MONGO_RETRY_COOLDOWN_SEC: float = 60.0


def get_mongo_client() -> Optional[pymongo.MongoClient]:
    global _mongo_client, _last_mongo_failure_ts
    if _mongo_client is None:
        uri = settings.MONGODB_URI
        if uri and (time.monotonic() - _last_mongo_failure_ts >= _MONGO_RETRY_COOLDOWN_SEC or _last_mongo_failure_ts == 0.0):
            try:
                _mongo_client = pymongo.MongoClient(
                    uri,
                    serverSelectionTimeoutMS=5000,
                    connectTimeoutMS=5000,
                )
                # Quick verification
                _mongo_client.admin.command("ping")
                _last_mongo_failure_ts = 0.0
                logger.info("[OK] Connected to MongoDB Atlas cluster.")
            except Exception as e:
                logger.warning(f"[WARNING] MongoDB Atlas connection failed: {e}. Falling back to SQLite if needed.")
                _mongo_client = None
                _last_mongo_failure_ts = time.monotonic()
    return _mongo_client


def get_mongo_db() -> Optional[Database]:
    global _mongo_db
    if _mongo_db is None:
        client = get_mongo_client()
        if client:
            _mongo_db = client[settings.MONGODB_DB_NAME]
    return _mongo_db


def reset_mongo_connection() -> None:
    """Clears cached MongoDB client/db handles after a connection failure."""
    global _mongo_client, _mongo_db
    _mongo_client = None
    _mongo_db = None


def is_mongo_connected() -> bool:
    try:
        client = get_mongo_client()
        if client:
            client.admin.command("ping")
            return True
    except Exception:
        pass
    return False


def init_mongo_indexes():
    """Initializes collections and indexes in MongoDB Atlas."""
    db = get_mongo_db()
    if db is None:
        return
    try:
        db.farmer_profiles.create_index(
            [("mobile_number", pymongo.ASCENDING)],
            unique=True,
        )
    except DuplicateKeyError as error:
        logger.error(
            "Cannot enforce unique farmer mobile numbers: existing duplicate numbers must be resolved."
        )
        raise RuntimeError(
            "Cannot enforce unique farmer mobile numbers: existing duplicate numbers must be resolved."
        ) from error

    try:
        db.users.create_index([("email", pymongo.ASCENDING)], unique=True)
        db.users.create_index([("id", pymongo.ASCENDING)], unique=True)
        db.farmer_profiles.create_index([("user_id", pymongo.ASCENDING)], unique=True)
        db.diagnosis_records.create_index([("sample_id", pymongo.ASCENDING)], unique=True)
        db.diagnosis_records.create_index([("id", pymongo.ASCENDING)])
        db.diagnosis_records.create_index([("timestamp", pymongo.DESCENDING)])
        db.revoked_tokens.create_index([("token_id", pymongo.ASCENDING)], unique=True)
        db.revoked_tokens.create_index([("expires_at", pymongo.ASCENDING)], expireAfterSeconds=0)
        db.password_reset_tokens.create_index([("user_id", pymongo.ASCENDING)], unique=True)
        db.password_reset_tokens.create_index([("expires_at", pymongo.ASCENDING)], expireAfterSeconds=0)
        db.voice_notes.create_index([("owner_id", pymongo.ASCENDING), ("note_id", pymongo.ASCENDING)], unique=True)
        logger.info("[OK] MongoDB Atlas indexes initialized.")
    except Exception as e:
        logger.warning(f"[WARNING] Could not create MongoDB indexes: {e}")
