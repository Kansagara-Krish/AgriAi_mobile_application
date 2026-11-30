import logging
from typing import Optional
import pymongo
from pymongo.database import Database
from app.core.config import settings

logger = logging.getLogger("agriai.mongo")

_mongo_client: Optional[pymongo.MongoClient] = None
_mongo_db: Optional[Database] = None


def get_mongo_client() -> Optional[pymongo.MongoClient]:
    global _mongo_client
    if _mongo_client is None:
        uri = settings.MONGODB_URI
        if uri:
            try:
                _mongo_client = pymongo.MongoClient(
                    uri,
                    serverSelectionTimeoutMS=5000,
                    connectTimeoutMS=5000,
                )
                # Quick verification
                _mongo_client.admin.command("ping")
                logger.info("[OK] Connected to MongoDB Atlas cluster.")
            except Exception as e:
                logger.warning(f"[WARNING] MongoDB Atlas connection failed: {e}. Falling back to SQLite if needed.")
                _mongo_client = None
    return _mongo_client


def get_mongo_db() -> Optional[Database]:
    global _mongo_db
    if _mongo_db is None:
        client = get_mongo_client()
        if client:
            _mongo_db = client[settings.MONGODB_DB_NAME]
    return _mongo_db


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
        db.users.create_index([("email", pymongo.ASCENDING)], unique=True)
        db.users.create_index([("id", pymongo.ASCENDING)], unique=True)
        db.farmer_profiles.create_index([("user_id", pymongo.ASCENDING)], unique=True)
        db.diagnosis_records.create_index([("sample_id", pymongo.ASCENDING)], unique=True)
        db.diagnosis_records.create_index([("id", pymongo.ASCENDING)])
        db.diagnosis_records.create_index([("timestamp", pymongo.DESCENDING)])
        db.revoked_tokens.create_index([("token_id", pymongo.ASCENDING)], unique=True)
        db.revoked_tokens.create_index([("expires_at", pymongo.ASCENDING)], expireAfterSeconds=0)
        logger.info("[OK] MongoDB Atlas indexes initialized.")
    except Exception as e:
        logger.warning(f"[WARNING] Could not create MongoDB indexes: {e}")
