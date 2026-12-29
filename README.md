# Orbit AI

An independent Flutter mobile AI workspace, developed as a portfolio project. Android and iOS are scaffolded. Includes chat, pasted-text document Q&A and a session task workspace.

## Mobile screenshots

The screens below are captured directly from the current Flutter widget tree at a 390 × 844 logical mobile viewport (2× PNG). The chat uses a deterministic demo response for reproducibility; these are not device screenshots or simulated live AI results.

| Home | Chat | Documents |
| --- | --- | --- |
| <img src="docs/screenshots/home.png" width="230" alt="Home"/> | <img src="docs/screenshots/chat.png" width="230" alt="Chat"/> | <img src="docs/screenshots/documents.png" width="230" alt="Documents"/> |

| Document Q&A | AI tasks |
| --- | --- |
| <img src="docs/screenshots/document-detail.png" width="230" alt="Document Q&A"/> | <img src="docs/screenshots/tasks.png" width="230" alt="AI tasks"/> |

## Design direction

This concept board illustrates the intended six-screen product. The concept is a design target, not an exact representation of the current implementation. Voice and PDF upload are not implemented.

![Orbit AI six-screen concept board](docs/design/concept.png)

## What works
- Dark violet mobile home and chat UI.
- Typed HTTP transport, Riverpod controller, input validation and retryable failure states.
- FastAPI endpoint with explicit demo response when no credentials are configured.
- Optional server-side model configuration; no key is embedded in Flutter.
- Session document library and contextual Q&A via the configured chat endpoint.
- Manual task checklist and AI-assisted suggestions (not automatic task creation).
- Backend and widget tests.

## Local setup
Prerequisites: Flutter 3.47.8 / Dart 3.13.7 and Python 3.13.
From the repository root:

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r backend/requirements.txt
python -m uvicorn backend.app:app --host 127.0.0.1 --port 8000
```

In another terminal:

```bash
flutter pub get
flutter run
```

The default endpoint is Android emulator host `10.0.2.2:8000` or iOS simulator loopback `127.0.0.1:8000`. Override using `--dart-define=ORBIT_API_URL=https://your-development-api.example`. Android cleartext is enabled only in debug builds for emulator development. Use TLS for remote or release endpoints.

For optional live generation, set `ORBIT_API_KEY` and `ORBIT_MODEL` on the **backend process** without committing them. The model integration has not been exercised with live credentials; demo mode is sufficient to verify the API contract. See [Render deployment](DEPLOYMENT.md) for the protected reviewer sandbox. Production authentication, rate limiting, privacy controls and persistence remain future work.

## Verification
```bash
python -m pytest -q backend/tests
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

## Roadmap
- Streaming responses, persistent authenticated chat history and PostgreSQL.
- Document upload, retrieval and source citations.
- Voice assistant, PDF import and persistent tasks.
- Device builds, end-to-end tests and accessibility review.

The visual design is inspired by the original Orbit AI portfolio mockup. No company source code, assets, or business logic are included.

## Hosted reviewer sandbox

Python service code stays in `backend/` in this repository; Flutter remains in `lib/`. See [deployment instructions](DEPLOYMENT.md) and the [Render Blueprint](render.yaml). The protected HTTPS gateway is deployed as a free Docker web service on Render. [Live health check](https://shaukatali-orbit-ai-api.onrender.com/health). Verified HTTP 200 for health and HTTP 401 for an unauthenticated application request on 29 December 2026. Live OpenAI calls and native-device connections have not been verified. Configure model/key only in server environment secrets. Free Render instances have ephemeral storage and cold starts.

**Verification scope:** Flutter static analysis, widget tests and deterministic screen captures; no claim of physical-device release certification or complete concept-board parity.
