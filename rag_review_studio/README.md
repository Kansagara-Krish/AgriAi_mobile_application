# AgriAI RAG Review Studio

A local web page for reviewing AgriAI retrieval-augmented answers with a human in the loop. It is a separate tool at the repository root and is not part of Flutter's Android source or APK asset folders.

## Start it

1. Make sure the AgriAI Python environment and backend dependencies are available.
2. Make sure `backend/.env` has `OPENAI_API_KEY` and the selected answer model is available to that key.
3. Ensure the crop PDFs have already been indexed into the backend Chroma/FAISS store.
4. Run `start_review_studio.bat`, or run `python app.py` from this folder.
5. Open `http://127.0.0.1:8765`.

The dashboard binds to the local computer only. The OpenAI key stays on the server and is never sent to the browser. The embedding model and retrieval run locally; an OpenAI request is made only when you click **Generate answer**. Generating again is another request. Failed model calls are also counted.

## Review flow

1. Start a fresh session or resume a saved one. Each session keeps the selected answer model.
2. Use the built-in 55 golden cases; no test-case import is needed.
3. Generate one answer when ready. Review the answer alongside the reference and the actual retrieved text, source PDF, and page number.
4. Choose **Looks good**, **Needs fixing**, or **Not sure**. If something needs fixing, select the main problem and optionally add a note.
5. Open Session results for the human pass rate, common problem counts, per-crop breakdown, and request log. Export a JSON report when needed.

## What the review results mean

The page does not ask reviewers to rate technical RAG metrics. Python counts the human decisions and common issue reasons. Results show a human pass rate, not an official RAGAS measurement. No judge model scores responses.

## Saving and deleting

Sessions, answers, review decisions, request timestamps, model names, and token counts are saved in `data/review_sessions.sqlite3`. Closing the page or stopping the server does not clear them. Start a new session for a clean run. Delete a session in **Sessions & settings** to remove its answers, decisions, and request history.

Times are stored and displayed in India Standard Time (IST). The overall request total is the number of answer-model API attempts across sessions that have not been deleted. It does not count local embeddings or Python score calculations as model requests.

## APK boundary

This folder is outside `frontend/`, and the Android build packages only Flutter's configured app assets. The review studio is not copied into an APK.
