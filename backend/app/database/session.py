from sqlalchemy import create_engine, inspect, text
from sqlalchemy.exc import IntegrityError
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
        if "auth_version" not in columns:
            connection.exec_driver_sql(
                "ALTER TABLE users ADD COLUMN auth_version INTEGER NOT NULL DEFAULT 0"
            )
            columns.add("auth_version")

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
    """Ensure diagnosis_records has columns added after the initial release."""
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
        if "user_id" not in columns:
            connection.exec_driver_sql("ALTER TABLE diagnosis_records ADD COLUMN user_id INTEGER")
        if "farmer_details_json" not in columns:
            connection.exec_driver_sql("ALTER TABLE diagnosis_records ADD COLUMN farmer_details_json TEXT")
        connection.exec_driver_sql(
            "CREATE INDEX IF NOT EXISTS ix_diagnosis_records_user_id "
            "ON diagnosis_records (user_id)"
        )


def migrate_mobile_number_uniqueness(database_engine=engine):
    """Create the unique mobile index on existing farmer profile tables."""
    if "farmer_profiles" not in inspect(database_engine).get_table_names():
        return

    with database_engine.connect() as connection:
        duplicate = connection.execute(
            text(
                "SELECT 1 FROM farmer_profiles "
                "GROUP BY mobile_number HAVING COUNT(*) > 1 LIMIT 1"
            )
        ).first()
    if duplicate:
        raise RuntimeError(
            "Cannot enforce unique farmer mobile numbers: existing duplicate numbers must be resolved."
        )

    mobile_index = next(
        index
        for index in Base.metadata.tables["farmer_profiles"].indexes
        if index.name == "ix_farmer_profiles_mobile_number"
    )
    try:
        mobile_index.create(bind=database_engine, checkfirst=True)
    except IntegrityError as error:
        raise RuntimeError(
            "Cannot enforce unique farmer mobile numbers: existing duplicate numbers must be resolved."
        ) from error



def migrate_whatsapp_opt_in(database_engine=engine):
    """Add the WhatsApp notification consent flag to existing SQLite profiles."""
    if database_engine.dialect.name != "sqlite":
        return
    if "farmer_profiles" not in inspect(database_engine).get_table_names():
        return
    with database_engine.connect() as connection:
        columns = {
            column[1]
            for column in connection.exec_driver_sql("PRAGMA table_info(farmer_profiles)")
        }
    if "whatsapp_opt_in" not in columns:
        with database_engine.begin() as connection:
            connection.exec_driver_sql(
                "ALTER TABLE farmer_profiles ADD COLUMN whatsapp_opt_in BOOLEAN NOT NULL DEFAULT 0"
            )


def init_db():
    """Initializes tables in the SQLite database."""
    Base.metadata.create_all(bind=engine)
    migrate_legacy_auth_schema(engine)
    migrate_whatsapp_opt_in(engine)
    migrate_mobile_number_uniqueness(engine)
    migrate_diagnosis_schema(engine)

def get_db():
    """FastAPI dependency for obtaining a database session."""
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
