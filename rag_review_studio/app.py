"""Local, human-in-the-loop RAG review dashboard for AgriAI."""
from __future__ import annotations

import json
import sqlite3
import sys
import time
import uuid
from contextlib import contextmanager
from datetime import datetime, timedelta, timezone
from pathlib import Path
from typing import Any, Iterator

from fastapi import FastAPI, HTTPException
from fastapi.responses import FileResponse
from fastapi.staticfiles import StaticFiles
from pydantic import BaseModel, Field

ROOT = Path(__file__).resolve().parent
REPO_ROOT = ROOT.parent
BACKEND_DIR = REPO_ROOT / "backend"
sys.path.insert(0, str(BACKEND_DIR))

from app.core.config import settings  # noqa: E402
from app.services.disease_labels import disease_pdf_terms  # noqa: E402

CASES: list[dict[str, Any]] = json.loads((ROOT / "cases.json").read_text(encoding="utf-8"))
DB_PATH = ROOT / "data" / "review_sessions.sqlite3"
DB_PATH.parent.mkdir(parents=True, exist_ok=True)
LOCAL_TZ = timezone(timedelta(hours=5, minutes=30), "IST")
app = FastAPI(title="AgriAI Human RAG Review", docs_url=None, redoc_url=None)
app.mount("/static", StaticFiles(directory=ROOT / "static"), name="static")


def now_local() -> str:
    return datetime.now(LOCAL_TZ).isoformat(timespec="seconds")


@contextmanager
def connect() -> Iterator[sqlite3.Connection]:
    db = sqlite3.connect(DB_PATH, timeout=30)
    db.row_factory = sqlite3.Row
    db.execute("PRAGMA foreign_keys = ON")
    try:
        yield db
        db.commit()
    except Exception:
        db.rollback()
        raise
    finally:
        db.close()


def init_db() -> None:
    with connect() as db:
        db.executescript(
            """
            CREATE TABLE IF NOT EXISTS sessions (
                id TEXT PRIMARY KEY,
                name TEXT NOT NULL,
                model TEXT NOT NULL,
                cases_json TEXT NOT NULL DEFAULT '[]',
                created_at TEXT NOT NULL,
                updated_at TEXT NOT NULL
            );
            CREATE TABLE IF NOT EXISTS model_requests (
                id TEXT PRIMARY KEY,
                session_id TEXT NOT NULL REFERENCES sessions(id) ON DELETE CASCADE,
                case_id TEXT NOT NULL,
                model TEXT NOT NULL,
                started_at TEXT NOT NULL,
                finished_at TEXT,
                elapsed_ms INTEGER,
                status TEXT NOT NULL,
                error TEXT,
                prompt_tokens INTEGER,
                completion_tokens INTEGER
            );
            CREATE TABLE IF NOT EXISTS answers (
                session_id TEXT NOT NULL REFERENCES sessions(id) ON DELETE CASCADE,
                case_id TEXT NOT NULL,
                request_id TEXT NOT NULL REFERENCES model_requests(id) ON DELETE CASCADE,
                answer TEXT NOT NULL,
                contexts_json TEXT NOT NULL,
                retrieved_sources_json TEXT NOT NULL,
                updated_at TEXT NOT NULL,
                PRIMARY KEY (session_id, case_id)
            );
            CREATE TABLE IF NOT EXISTS reviews (
                session_id TEXT NOT NULL REFERENCES sessions(id) ON DELETE CASCADE,
                case_id TEXT NOT NULL,
                verdict TEXT NOT NULL,
                ratings_json TEXT NOT NULL DEFAULT '{}',
                reason TEXT NOT NULL DEFAULT '',
                notes TEXT NOT NULL DEFAULT '',
                updated_at TEXT NOT NULL,
                PRIMARY KEY (session_id, case_id)
            );
            """
        )
        review_columns = {row["name"] for row in db.execute("PRAGMA table_info(reviews)")}
        if "reason" not in review_columns:
            db.execute("ALTER TABLE reviews ADD COLUMN reason TEXT NOT NULL DEFAULT ''")


init_db()


class SessionCreate(BaseModel):
    name: str = Field(min_length=1, max_length=80)
    model: str = Field(min_length=1, max_length=120)
    cases: list[dict[str, Any]] | None = None


class ReviewSave(BaseModel):
    case_id: str
    verdict: str
    reason: str = ""
    notes: str = ""


_rag_services: tuple[Any, Any] | None = None
_llm_services: dict[str, Any] = {}


def rag_services() -> tuple[Any, Any]:
    global _rag_services
    if _rag_services is None:
        from app.services.embedding_service import MultilingualEmbeddingService
        from app.services.vector_store_service import VectorStoreService

        embedding = MultilingualEmbeddingService()
        if not embedding.is_loaded:
            raise RuntimeError(
                "The multilingual embedding model could not be loaded. Check the backend model setup before generating answers."
            )
        store = VectorStoreService()
        if store.faiss_index is None or store.faiss_index.ntotal == 0:
            raise RuntimeError("The RAG index is empty. Index the crop PDFs before generating answers.")
        _rag_services = (embedding, store)
    return _rag_services


def llm_service(model: str) -> Any:
    from app.services.llm_service import OpenAILLMService

    if model not in _llm_services:
        service = OpenAILLMService(openai_model=model)
        if not service.is_loaded or service.client is None:
            raise RuntimeError("OPENAI_API_KEY is missing or the OpenAI client could not be initialized.")
        _llm_services[model] = service
    return _llm_services[model]


def request_totals(db: sqlite3.Connection) -> dict[str, Any]:
    row = db.execute(
        "SELECT COUNT(*) AS total, MIN(started_at) AS first_at, MAX(started_at) AS last_at, "
        "COALESCE(SUM(prompt_tokens),0) AS prompt_tokens, "
        "COALESCE(SUM(completion_tokens),0) AS completion_tokens FROM model_requests"
    ).fetchone()
    return {"total": row["total"], "first_at": row["first_at"], "last_at": row["last_at"],
            "prompt_tokens": row["prompt_tokens"], "completion_tokens": row["completion_tokens"]}


def session_summary(db: sqlite3.Connection, session_id: str) -> dict[str, Any]:
    session = db.execute("SELECT * FROM sessions WHERE id = ?", (session_id,)).fetchone()
    if not session:
        raise HTTPException(404, "Session not found")
    req = db.execute(
        "SELECT COUNT(*) AS total, SUM(CASE WHEN status='success' THEN 1 ELSE 0 END) AS successful, "
        "MIN(started_at) AS first_at, MAX(started_at) AS last_at FROM model_requests WHERE session_id = ?",
        (session_id,),
    ).fetchone()
    review_rows = db.execute(
        "SELECT case_id, verdict, reason, notes, updated_at FROM reviews WHERE session_id = ?",
        (session_id,),
    ).fetchall()
    by_case = {row["case_id"]: dict(row) for row in review_rows}
    session_cases = json.loads(session["cases_json"] or "[]") or CASES
    verdict_counts = {key: sum(1 for row in review_rows if row["verdict"] == key)
                      for key in ("looks_good", "needs_fix", "unsure")}
    reason_counts: dict[str, int] = {}
    for row in review_rows:
        if row["reason"]:
            reason_counts[row["reason"]] = reason_counts.get(row["reason"], 0) + 1
    return {
        "id": session["id"], "name": session["name"], "model": session["model"],
        "created_at": session["created_at"], "updated_at": session["updated_at"],
        "request_count": req["total"], "successful_requests": req["successful"] or 0,
        "first_request_at": req["first_at"], "last_request_at": req["last_at"],
        "reviewed_count": len(review_rows), "total_cases": len(session_cases),
        "verdict_counts": verdict_counts,
        "pass_rate": round(verdict_counts["looks_good"] / len(review_rows) * 100, 1) if review_rows else None,
        "reason_counts": reason_counts,
        "reviewed_case_ids": list(by_case),
    }


@app.get("/")
def index() -> FileResponse:
    return FileResponse(ROOT / "static" / "index.html")


@app.get("/api/bootstrap")
def bootstrap() -> dict[str, Any]:
    with connect() as db:
        sessions = db.execute("SELECT id FROM sessions ORDER BY created_at DESC").fetchall()
        all_sessions = [session_summary(db, row["id"]) for row in sessions]
        models = db.execute(
            "SELECT model, COUNT(*) AS requests FROM model_requests GROUP BY model ORDER BY requests DESC"
        ).fetchall()
        request_log = db.execute(
            "SELECT r.id, r.session_id, s.name AS session_name, r.case_id, r.model, r.started_at, "
            "r.finished_at, r.elapsed_ms, r.status, r.error, r.prompt_tokens, r.completion_tokens "
            "FROM model_requests r JOIN sessions s ON s.id=r.session_id "
            "ORDER BY r.started_at DESC LIMIT 1000"
        ).fetchall()
        return {
            "cases": CASES,
            "sessions": all_sessions,
            "total_requests": request_totals(db),
            "models": [dict(row) for row in models],
            "request_log": [dict(row) for row in request_log],
            "default_model": settings.OPENAI_MODEL,
            "timezone": "Asia/Kolkata",
        }


@app.post("/api/sessions")
def create_session(data: SessionCreate) -> dict[str, Any]:
    cases = validate_cases(data.cases or CASES)
    session_id = str(uuid.uuid4())
    timestamp = now_local()
    with connect() as db:
        db.execute(
            "INSERT INTO sessions (id, name, model, cases_json, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?)",
            (session_id, data.name.strip(), data.model.strip(), json.dumps(cases, ensure_ascii=False), timestamp, timestamp),
        )
    return {"id": session_id}


@app.get("/api/sessions/{session_id}")
def get_session(session_id: str) -> dict[str, Any]:
    with connect() as db:
        summary = session_summary(db, session_id)
        answers = db.execute(
            "SELECT * FROM answers WHERE session_id = ?", (session_id,)
        ).fetchall()
        reviews = db.execute(
            "SELECT * FROM reviews WHERE session_id = ?", (session_id,)
        ).fetchall()
        requests = db.execute(
            "SELECT * FROM model_requests WHERE session_id = ? ORDER BY started_at", (session_id,)
        ).fetchall()
    return {
        "session": summary,
        "cases": _session_cases(session_id),
        "answers": {
            row["case_id"]: {
                "answer": row["answer"], "contexts": json.loads(row["contexts_json"]),
                "retrieved_sources": json.loads(row["retrieved_sources_json"]),
                "request_id": row["request_id"], "updated_at": row["updated_at"],
            } for row in answers
        },
        "reviews": {
            row["case_id"]: {
                "verdict": row["verdict"], "reason": row["reason"],
                "notes": row["notes"], "updated_at": row["updated_at"],
            } for row in reviews
        },
        "requests": [dict(row) for row in requests],
    }


@app.post("/api/sessions/{session_id}/cases/{case_id}/generate")
def generate_answer(session_id: str, case_id: str) -> dict[str, Any]:
    with connect() as db:
        session = db.execute("SELECT * FROM sessions WHERE id = ?", (session_id,)).fetchone()
        if not session:
            raise HTTPException(404, "Session not found")
        model = session["model"]
        cases = json.loads(session["cases_json"] or "[]") or CASES
        case = next((item for item in cases if item["id"] == case_id), None)
        if not case:
            raise HTTPException(404, "Question not found in this session")

    try:
        embedding, store = rag_services()
        from app.services.intent_service import IntentService
        from app.services.language_service import LanguageService

        rag_query = f"{case['question']}\nCrop context: {case['crop']}"
        crop = case["crop"]
        hits = store.search(
            query_embedding=embedding.embed_query(rag_query),
            top_k=settings.TOP_K,
            similarity_threshold=settings.SIMILARITY_THRESHOLD,
            crop_filter=crop,
            query_text=rag_query,
        )
        hits = [
            hit for hit in hits
            if (hit.get("metadata", {}).get("crop") or "").strip().casefold() == crop.casefold()
        ]
        intent = IntentService.classify_intent(case["question"], has_diagnosis=False, has_crop=True)
        language = LanguageService.detect_language(case["question"], preferred=case["language"])
        generator = llm_service(model)
        messages = generator._build_openai_messages(
            intent=intent,
            user_message=case["question"],
            language=language,
            agri_context={"crop": crop},
            rag_context=hits,
            conversation_history=[],
            warnings=[],
        )
    except Exception as exc:
        raise HTTPException(503, str(exc)) from exc

    request_id = str(uuid.uuid4())
    started_at = now_local()
    started_clock = time.perf_counter()
    with connect() as db:
        db.execute(
            "INSERT INTO model_requests (id, session_id, case_id, model, started_at, status) "
            "VALUES (?, ?, ?, ?, ?, 'pending')",
            (request_id, session_id, case_id, model, started_at),
        )
        db.execute("UPDATE sessions SET updated_at = ? WHERE id = ?", (started_at, session_id))

    try:
        model_lower = model.casefold()
        kwargs: dict[str, Any] = {"model": model, "messages": messages}
        if model_lower.startswith(("gpt-5", "gpt-6", "o1", "o3", "o4")):
            kwargs["max_completion_tokens"] = min(settings.LLM_MAX_NEW_TOKENS, 1200)
        else:
            kwargs["temperature"] = 0.2
            kwargs["max_tokens"] = min(settings.LLM_MAX_NEW_TOKENS, 1200)
        # Disable SDK retries so one dashboard click corresponds to one counted API request.
        response = generator.client.with_options(max_retries=0).chat.completions.create(**kwargs)
        answer = (response.choices[0].message.content or "").strip()
        if not answer:
            raise RuntimeError("The selected model returned an empty answer.")
        usage = response.usage
        prompt_tokens = getattr(usage, "prompt_tokens", None) if usage else None
        completion_tokens = getattr(usage, "completion_tokens", None) if usage else None
        elapsed_ms = int((time.perf_counter() - started_clock) * 1000)
        finished_at = now_local()
        contexts = [
            {"text": h.get("text", ""), "metadata": h.get("metadata", {}), "score": h.get("score")}
            for h in hits
        ]
        sources = sorted({str(h.get("metadata", {}).get("document_name") or "Unknown") for h in hits})
        with connect() as db:
            db.execute(
                "UPDATE model_requests SET finished_at=?, elapsed_ms=?, status='success', "
                "prompt_tokens=?, completion_tokens=? WHERE id=?",
                (finished_at, elapsed_ms, prompt_tokens, completion_tokens, request_id),
            )
            db.execute(
                "INSERT INTO answers (session_id, case_id, request_id, answer, contexts_json, "
                "retrieved_sources_json, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?) "
                "ON CONFLICT(session_id, case_id) DO UPDATE SET request_id=excluded.request_id, "
                "answer=excluded.answer, contexts_json=excluded.contexts_json, "
                "retrieved_sources_json=excluded.retrieved_sources_json, updated_at=excluded.updated_at",
                (session_id, case_id, request_id, answer, json.dumps(contexts, ensure_ascii=False),
                 json.dumps(sources, ensure_ascii=False), finished_at),
            )
            db.execute("DELETE FROM reviews WHERE session_id=? AND case_id=?", (session_id, case_id))
        return {"request_id": request_id, "model": model, "answer": answer, "contexts": contexts,
                "retrieved_sources": sources, "prompt_tokens": prompt_tokens,
                "completion_tokens": completion_tokens, "elapsed_ms": elapsed_ms, "updated_at": finished_at}
    except Exception as exc:
        elapsed_ms = int((time.perf_counter() - started_clock) * 1000)
        finished_at = now_local()
        with connect() as db:
            db.execute(
                "UPDATE model_requests SET finished_at=?, elapsed_ms=?, status='failed', error=? WHERE id=?",
                (finished_at, elapsed_ms, str(exc)[:500], request_id),
            )
        raise HTTPException(502, f"Model request failed and was counted: {exc}") from exc


@app.put("/api/sessions/{session_id}/review")
def save_review(session_id: str, review: ReviewSave) -> dict[str, Any]:
    if review.verdict not in {"looks_good", "needs_fix", "unsure"}:
        raise HTTPException(422, "Choose Looks good, Needs fixing, or Not sure")
    valid_reasons = {"unsupported_claim", "wrong_crop", "misses_question", "poor_retrieval", "language", "unsafe_advice", "other"}
    if review.reason and review.reason not in valid_reasons:
        raise HTTPException(422, "Choose a listed issue reason")
    if review.verdict == "needs_fix" and not review.reason:
        raise HTTPException(422, "Choose the main issue to continue")
    timestamp = now_local()
    with connect() as db:
        if not db.execute("SELECT 1 FROM sessions WHERE id=?", (session_id,)).fetchone():
            raise HTTPException(404, "Session not found")
        if not db.execute("SELECT 1 FROM answers WHERE session_id=? AND case_id=?", (session_id, review.case_id)).fetchone():
            raise HTTPException(409, "Generate an answer before reviewing it")
        db.execute(
            "INSERT INTO reviews (session_id, case_id, verdict, ratings_json, reason, notes, updated_at) "
            "VALUES (?, ?, ?, '{}', ?, ?, ?) ON CONFLICT(session_id, case_id) DO UPDATE SET "
            "verdict=excluded.verdict, reason=excluded.reason, notes=excluded.notes, updated_at=excluded.updated_at",
            (session_id, review.case_id, review.verdict, review.reason, review.notes[:2000], timestamp),
        )
        db.execute("UPDATE sessions SET updated_at=? WHERE id=?", (timestamp, session_id))
    return {"saved": True, "updated_at": timestamp}


@app.delete("/api/sessions/{session_id}")
def delete_session(session_id: str) -> dict[str, bool]:
    with connect() as db:
        result = db.execute("DELETE FROM sessions WHERE id=?", (session_id,))
        if result.rowcount == 0:
            raise HTTPException(404, "Session not found")
    return {"deleted": True}


@app.get("/api/sessions/{session_id}/export")
def export_session(session_id: str) -> dict[str, Any]:
    snapshot = get_session(session_id)
    case_rows = []
    for case in snapshot["cases"]:
        case_rows.append({
            **case,
            "answer": snapshot["answers"].get(case["id"]),
            "human_review": snapshot["reviews"].get(case["id"]),
        })
    return {"session": snapshot["session"], "cases": case_rows, "requests": snapshot["requests"]}


def validate_cases(raw_cases: list[dict[str, Any]]) -> list[dict[str, Any]]:
    if not raw_cases or len(raw_cases) > 500:
        raise HTTPException(422, "A session needs between 1 and 500 JSON test cases")
    seen: set[str] = set()
    normalized = []
    for index, raw in enumerate(raw_cases, 1):
        if not isinstance(raw, dict):
            raise HTTPException(422, f"Test case {index} must be a JSON object")
        case = {
            "id": str(raw.get("id") or f"CASE_{index:03d}").strip(),
            "crop": str(raw.get("crop") or raw.get("crop_name") or "").strip(),
            "language": str(raw.get("language") or raw.get("lang") or "en").strip().lower(),
            "question": str(raw.get("question") or raw.get("query") or raw.get("user_input") or "").strip(),
            "ground_truth": str(raw.get("ground_truth") or raw.get("reference") or raw.get("expected_answer") or "").strip(),
            "source_pdf": str(raw.get("source_pdf") or "").strip(),
        }
        if not all(case[key] for key in ("id", "crop", "language", "question", "ground_truth")):
            raise HTTPException(422, f"Test case {index} must include id, crop, language, question, and ground_truth")
        if case["id"] in seen:
            raise HTTPException(422, f"Duplicate test case id: {case['id']}")
        if case["language"] not in {"en", "gu", "hi"}:
            raise HTTPException(422, f"Unsupported language in test case {case['id']}; use en, gu, or hi")
        seen.add(case["id"])
        normalized.append(case)
    return normalized


def _session_cases(session_id: str) -> list[dict[str, Any]]:
    with connect() as db:
        row = db.execute("SELECT cases_json FROM sessions WHERE id=?", (session_id,)).fetchone()
    return (json.loads(row["cases_json"] or "[]") or CASES) if row else CASES


@app.post("/api/sessions/{session_id}/import-cases")
def import_cases(session_id: str, payload: Any) -> dict[str, Any]:
    try:
        raw_cases = payload.get("cases", payload) if isinstance(payload, dict) else payload
        cases = validate_cases(raw_cases)
    except AttributeError as exc:
        raise HTTPException(422, "JSON must be a list of test cases or an object with a cases list") from exc
    timestamp = now_local()
    with connect() as db:
        if not db.execute("SELECT 1 FROM sessions WHERE id=?", (session_id,)).fetchone():
            raise HTTPException(404, "Session not found")
        if db.execute("SELECT 1 FROM model_requests WHERE session_id=?", (session_id,)).fetchone():
            raise HTTPException(409, "Import test cases before generating answers in this session")
        db.execute("UPDATE sessions SET cases_json=?, updated_at=? WHERE id=?",
                   (json.dumps(cases, ensure_ascii=False), timestamp, session_id))
    return {"imported": len(cases)}


if __name__ == "__main__":
    import uvicorn

    uvicorn.run(app, host="127.0.0.1", port=8765, reload=False)

