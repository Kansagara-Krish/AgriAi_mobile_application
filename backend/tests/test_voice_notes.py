from __future__ import annotations

import base64
from datetime import datetime, timezone
from types import SimpleNamespace
from uuid import uuid4

import pytest
from fastapi import FastAPI
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool

from app.api import note_routes
from app.models.db_models import Base


@pytest.fixture
def notes_client(tmp_path, monkeypatch):
    engine = create_engine(
        "sqlite://",
        connect_args={"check_same_thread": False},
        poolclass=StaticPool,
    )
    Base.metadata.create_all(engine)
    factory = sessionmaker(bind=engine, expire_on_commit=False)
    owner = {"id": "farmer-a"}
    monkeypatch.setattr(note_routes, "get_mongo_db", lambda: None)
    monkeypatch.setattr(note_routes.settings, "NOTES_MEDIA_DIR", tmp_path / "private-notes")

    def get_db():
        session = factory()
        try:
            yield session
        finally:
            session.close()

    def current_user():
        return SimpleNamespace(id=owner["id"], role="farmer"), {}

    app = FastAPI()
    app.include_router(note_routes.router, prefix="/api")
    app.dependency_overrides[note_routes.get_db] = get_db
    app.dependency_overrides[note_routes.get_current_user] = current_user
    with TestClient(app) as client:
        yield client, owner
    app.dependency_overrides.clear()
    engine.dispose()


def test_private_notes_sync_and_photo_access_is_owner_scoped(notes_client):
    client, owner = notes_client
    note_id, photo_id = str(uuid4()), str(uuid4())
    photo = b"private-photo-bytes"
    now = datetime.now(timezone.utc).isoformat()
    payload = {
        "title": "Wheat leaf spots",
        "transcript": "Brown spots appeared after the rain.",
        "language": "en",
        "created_at": now,
        "updated_at": now,
        "is_deleted": False,
        "photos": [{"photo_id": photo_id, "data_base64": base64.b64encode(photo).decode()}],
    }

    saved = client.put(f"/api/notes/{note_id}", json=payload)
    assert saved.status_code == 200
    assert saved.json()["photo_ids"] == [photo_id]

    listed = client.get("/api/notes")
    assert listed.status_code == 200
    assert listed.json()["notes"][0]["title"] == "Wheat leaf spots"

    image = client.get(f"/api/notes/{note_id}/photos/{photo_id}")
    assert image.status_code == 200
    assert image.content == photo
    assert "no-store" in image.headers["cache-control"]

    owner["id"] = "farmer-b"
    assert client.get("/api/notes").json()["notes"] == []
    assert client.get(f"/api/notes/{note_id}/photos/{photo_id}").status_code == 404
