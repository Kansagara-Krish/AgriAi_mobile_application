import os

from sqlalchemy.exc import IntegrityError

from app.database.session import SessionLocal, init_db
from app.models.db_models import FarmerProfile, User
from app.services.auth_service import hash_password


def main() -> None:
    email = os.getenv("AGRIAI_DEMO_EMAIL", "").strip().lower()
    password = os.getenv("AGRIAI_DEMO_PASSWORD", "")
    if not email or not password:
        raise SystemExit(
            "Set AGRIAI_DEMO_EMAIL and AGRIAI_DEMO_PASSWORD before seeding."
        )

    init_db()
    db = SessionLocal()
    try:
        existing = db.query(User).filter(User.email == email).first()
        if existing is not None:
            profile = db.get(FarmerProfile, existing.id)
            profile_status = "profile complete" if profile is not None else "profile missing"
            account_status = "active" if existing.is_active else "disabled"
            print(
                f"Demo account {email} already exists ({account_status}, "
                f"{profile_status}, role={existing.role}); password left unchanged."
            )
            return

        user = User(
            email=email,
            password_hash=hash_password(password),
            role="farmer",
        )
        db.add(user)
        try:
            db.flush()
            db.add(
                FarmerProfile(
                    user_id=user.id,
                    full_name=os.getenv("AGRIAI_DEMO_NAME", "AgriAI Demo Farmer"),
                    mobile_number=os.getenv("AGRIAI_DEMO_MOBILE", "9999999999"),
                    country="India",
                    state="Gujarat",
                    preferred_language="en",
                )
            )
            db.commit()
        except IntegrityError:
            db.rollback()
            print(f"Demo account {email} was concurrently created; no changes made.")
            return
        print(f"Created farmer demo account: {email}")
    finally:
        db.close()


if __name__ == "__main__":
    main()
