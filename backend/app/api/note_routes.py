"""Private, owner-scoped voice notes and photo sync endpoints."""
from __future__ import annotations

import base64
import hashlib
import json
import shutil
import uuid
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

from fastapi import APIRouter, Depends, HTTPException, Response, status
from fastapi.responses import FileResponse
from pydantic import BaseModel, Field, field_validator
from sqlalchemy.orm import Session

from app.api.auth_routes import extract_user_identity, get_current_user
from app.api.deps import get_db
from app.core.config import settings
from app.database.mongo import get_mongo_db
from app.models.db_models import VoiceNoteRecord

router = APIRouter(prefix="/notes", tags=["Private farmer notes"])
_MAX_PHOTOS = 5
_MAX_PHOTO_BYTES = 4 * 1024 * 1024


def _utc_now() -> datetime:
    return datetime.now(timezone.utc)


def _as_utc(value: datetime | str) -> datetime:
    parsed = value if isinstance(value, datetime) else datetime.fromisoformat(value.replace("Z", "+00:00"))
    if parsed.tzinfo is None:
        parsed = parsed.replace(tzinfo=timezone.utc)
    return parsed.astimezone(timezone.utc)


def _owner_id(current_user: Any) -> str:
    try:
        target, _claims = current_user
    except (TypeError, ValueError):
        raise HTTPException(status_code=401, detail="authentication_required")
    identity = extract_user_identity(target)
    if identity is None or getattr(identity, "id", None) is None:
        raise HTTPException(status_code=401, detail="authentication_required")
    if str(getattr(identity, "role", "farmer")).lower() != "farmer":
        raise HTTPException(status_code=403, detail="farmer_account_required")
    return str(identity.id)


def _owner_dir(owner_id: str) -> Path:
    owner_key = hashlib.sha256(owner_id.encode("utf-8")).hexdigest()[:32]
    return settings.NOTES_MEDIA_DIR / owner_key


def _note_dir(owner_id: str, note_id: str) -> Path:
    return _owner_dir(owner_id) / note_id


def _parse_uuid(value: str, label: str) -> str:
    try:
        return str(uuid.UUID(value))
    except (ValueError, AttributeError, TypeError):
        raise HTTPException(status_code=422, detail=f"invalid_{label}")


class NotePhotoPayload(BaseModel):
    photo_id: str = Field(min_length=36, max_length=36)
    data_base64: str = Field(min_length=1, max_length=5_600_000)

    @field_validator("photo_id")
    @classmethod
    def validate_photo_id(cls, value: str) -> str:
        try:
            return str(uuid.UUID(value))
        except ValueError as error:
            raise ValueError("photo_id must be a UUID") from error


class NotePayload(BaseModel):
    title: str = Field(min_length=1, max_length=160)
    transcript: str = Field(default="", max_length=20_000)
    language: str = Field(default="en", pattern="^(en|hi|gu)$")
    created_at: datetime
    updated_at: datetime
    is_deleted: bool = False
    photos: list[NotePhotoPayload] = Field(default_factory=list, max_length=_MAX_PHOTOS)

    @field_validator("title")
    @classmethod
    def title_must_have_content(cls, value: str) -> str:
        cleaned = value.strip()
        if not cleaned:
            raise ValueError("title cannot be blank")
        return cleaned


def _read_notes(owner_id: str, db: Session) -> list[dict[str, Any]]:
    mongo = get_mongo_db()
    if mongo is not None:
        rows = list(mongo.voice_notes.find({"owner_id": owner_id}).sort("updated_at", -1))
        return [
            {
                "note_id": row["note_id"],
                "title": row["title"],
                "transcript": row.get("transcript", ""),
                "language": row.get("language", "en"),
                "created_at": row["created_at"],
                "updated_at": row["updated_at"],
                "is_deleted": bool(row.get("is_deleted", False)),
                "photo_ids": row.get("photo_ids", []),
            }
            for row in rows
        ]
    rows = (
        db.query(VoiceNoteRecord)
        .filter(VoiceNoteRecord.owner_id == owner_id)
        .order_by(VoiceNoteRecord.updated_at.desc())
        .all()
    )
    return [
        {
            "note_id": row.note_id,
            "title": row.title,
            "transcript": row.transcript,
            "language": row.language,
            "created_at": row.created_at,
            "updated_at": row.updated_at,
            "is_deleted": bool(row.is_deleted),
            "photo_ids": json.loads(row.photo_ids_json or "[]"),
        }
        for row in rows
    ]


@router.get("")
def list_notes(
    current_user: Any = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    owner_id = _owner_id(current_user)
    return {"notes": _read_notes(owner_id, db)}


@router.put("/{note_id}")
def save_note(
    note_id: str,
    payload: NotePayload,
    current_user: Any = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    note_id = _parse_uuid(note_id, "note_id")
    owner_id = _owner_id(current_user)
    created_at = _as_utc(payload.created_at).isoformat()
    updated_at = _as_utc(payload.updated_at).isoformat()
    mongo = get_mongo_db()

    if mongo is not None:
        collection = mongo.voice_notes
        existing = collection.find_one({"owner_id": owner_id, "note_id": note_id})
        if existing and _as_utc(existing["updated_at"]) > _as_utc(updated_at):
            return {
                "note_id": existing["note_id"],
                "updated_at": existing["updated_at"],
                "photo_ids": existing.get("photo_ids", []),
                "is_deleted": bool(existing.get("is_deleted", False)),
            }
    else:
        existing = (
            db.query(VoiceNoteRecord)
            .filter_by(owner_id=owner_id, note_id=note_id)
            .first()
        )
        if existing and _as_utc(existing.updated_at) > _as_utc(updated_at):
            return {
                "note_id": existing.note_id,
                "updated_at": existing.updated_at,
                "photo_ids": json.loads(existing.photo_ids_json or "[]"),
                "is_deleted": bool(existing.is_deleted),
            }

    photo_ids: list[str] = []
    decoded_photos: list[tuple[str, bytes]] = []
    if not payload.is_deleted:
        for photo in payload.photos:
            photo_id = _parse_uuid(photo.photo_id, "photo_id")
            encoded = photo.data_base64.split(",", 1)[-1]
            try:
                data = base64.b64decode(encoded, validate=True)
            except Exception as error:
                raise HTTPException(status_code=422, detail="invalid_photo_data") from error
            if not data or len(data) > _MAX_PHOTO_BYTES:
                raise HTTPException(status_code=413, detail="photo_size_limit_exceeded")
            photo_ids.append(photo_id)
            decoded_photos.append((photo_id, data))

    directory = _note_dir(owner_id, note_id)
    old_photo_ids: list[str] = []
    if existing:
        old_photo_ids = (
            existing.get("photo_ids", [])
            if mongo is not None
            else json.loads(existing.photo_ids_json or "[]")
        )

    if payload.is_deleted:
        photo_ids = []
    directory.mkdir(parents=True, exist_ok=True)
    for photo_id, data in decoded_photos:
        (directory / f"{photo_id}.jpg").write_bytes(data)
    for stale_photo_id in set(old_photo_ids) - set(photo_ids):
        try:
            (directory / f"{_parse_uuid(stale_photo_id, 'photo_id')}.jpg").unlink(missing_ok=True)
        except HTTPException:
            continue

    record = {
        "note_id": note_id,
        "owner_id": owner_id,
        "title": payload.title.strip(),
        "transcript": payload.transcript,
        "language": payload.language,
        "created_at": created_at,
        "updated_at": updated_at,
        "is_deleted": payload.is_deleted,
        "photo_ids": photo_ids,
    }
    if mongo is not None:
        mongo.voice_notes.update_one(
            {"owner_id": owner_id, "note_id": note_id},
            {"$set": record},
            upsert=True,
        )
    else:
        row = existing or VoiceNoteRecord(note_id=note_id, owner_id=owner_id)
        row.title = record["title"]
        row.transcript = record["transcript"]
        row.language = record["language"]
        row.created_at = created_at
        row.updated_at = updated_at
        row.is_deleted = payload.is_deleted
        row.photo_ids_json = json.dumps(photo_ids)
        db.add(row)
        db.commit()

    if payload.is_deleted and directory.exists():
        shutil.rmtree(directory, ignore_errors=True)
    return {
        "note_id": note_id,
        "updated_at": updated_at,
        "photo_ids": photo_ids,
        "is_deleted": payload.is_deleted,
    }


@router.get("/{note_id}/photos/{photo_id}")
def get_note_photo(
    note_id: str,
    photo_id: str,
    current_user: Any = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> FileResponse:
    note_id = _parse_uuid(note_id, "note_id")
    photo_id = _parse_uuid(photo_id, "photo_id")
    owner_id = _owner_id(current_user)
    mongo = get_mongo_db()
    if mongo is not None:
        note = mongo.voice_notes.find_one(
            {"owner_id": owner_id, "note_id": note_id, "is_deleted": {"$ne": True}}
        )
        photo_ids = note.get("photo_ids", []) if note else []
    else:
        note = (
            db.query(VoiceNoteRecord)
            .filter_by(owner_id=owner_id, note_id=note_id, is_deleted=False)
            .first()
        )
        photo_ids = json.loads(note.photo_ids_json or "[]") if note else []
    if note is None or photo_id not in photo_ids:
        raise HTTPException(status_code=404, detail="note_photo_not_found")

    path = _note_dir(owner_id, note_id) / f"{photo_id}.jpg"
    if not path.is_file():
        raise HTTPException(status_code=404, detail="note_photo_not_found")
    return FileResponse(
        path,
        media_type="image/jpeg",
        headers={"Cache-Control": "private, no-store"},
    )
