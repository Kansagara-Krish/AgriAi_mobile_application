from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from app.core.config import settings
from app.models.db_models import Base

# SQLite configuration with thread-safe settings
engine = create_engine(
    settings.DATABASE_URL,
    connect_args={"check_same_thread": False} if settings.DATABASE_URL.startswith("sqlite") else {},
    echo=False
)

SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)

def migrate_legacy_auth_schema(database_engine=engine):
    """Move pre-release inline user profile columns into farmer_profiles."""
    if database_engine.dialect.name != "sqlite":
        return

    with database_engine.begin() as connection:
        tables = set(
            connection.exec_driver_sql(
                "SELECT name FROM sqlite_master WHERE type='table'"
            ).scalars()
        )
        if "users" not in tables:
            return

        columns = {
            row[1]
            for row in connection.exec_driver_sql("PRAGMA table_info(users)").all()
        }
        legacy_profile_columns = {
            "full_name",
            "mobile_number",
            "country",
            "state",
            "district",
            "village_city",
            "preferred_language",
        }
        if not (columns & legacy_profile_columns):
            return

        profile_fields = (
            "full_name",
            "mobile_number",
            "country",
            "state",
            "district",
            "village_city",
            "preferred_language",
        )
        selected_fields = [
            "id",
            "full_name",
            "mobile_number",
            "COALESCE(country, 'India')",
            "COALESCE(state, 'Gujarat')",
            "district",
            "village_city",
            "COALESCE(preferred_language, 'en')",
        ]
        connection.exec_driver_sql(
            "INSERT OR IGNORE INTO farmer_profiles "
            "(user_id, full_name, mobile_number, country, state, district, "
            "village_city, preferred_language) "
            f"SELECT {', '.join(selected_fields)} FROM users"
        )

        for column in profile_fields:
            if column in columns:
                connection.exec_driver_sql(f'ALTER TABLE users DROP COLUMN "{column}"')


def migrate_diagnosis_schema(database_engine=engine):
    """Ensure diagnosis_records table has is_viewed column."""
    if database_engine.dialect.name != "sqlite":
        return

    with database_engine.begin() as connection:
        tables = set(
            connection.exec_driver_sql(
                "SELECT name FROM sqlite_master WHERE type='table'"
            ).scalars()
        )
        if "diagnosis_records" not in tables:
            return

        columns = {
            row[1]
            for row in connection.exec_driver_sql("PRAGMA table_info(diagnosis_records)").all()
        }
        if "is_viewed" not in columns:
            connection.exec_driver_sql("ALTER TABLE diagnosis_records ADD COLUMN is_viewed BOOLEAN DEFAULT 0")
        if "custom_name" not in columns:
            connection.exec_driver_sql("ALTER TABLE diagnosis_records ADD COLUMN custom_name VARCHAR(120)")


def init_db():
    """Initializes tables in the SQLite database."""
    Base.metadata.create_all(bind=engine)
    migrate_legacy_auth_schema(engine)
    migrate_diagnosis_schema(engine)

def get_db():
    """FastAPI dependency for obtaining a database session."""
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
