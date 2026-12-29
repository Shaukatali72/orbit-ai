# Orbit AI

An independent Flutter mobile AI workspace, developed as a portfolio project. Android and iOS are scaffolded. This is the **initial chat integration**, not the complete planned application.

## Mobile screenshots

The screens below are captured directly from the current Flutter widget tree at a 390 × 844 logical mobile viewport (2× PNG). The chat uses a deterministic demo response for reproducibility; these are not device screenshots or simulated live AI results.

| Home | Chat |
| --- | --- |
| <img src="docs/screenshots/home.png" width="280" alt="Orbit AI home screen"/> | <img src="docs/screenshots/chat.png" width="280" alt="Orbit AI chat with a demo reply"/> |

## Design direction

This concept board illustrates the intended six-screen product. Documents, voice and tasks are planned, not implemented.

![Orbit AI six-screen concept board](docs/design/concept.png)

## What works
- Dark violet mobile home and chat UI.
- Typed HTTP transport, Riverpod controller, input validation and retryable failure states.
- FastAPI endpoint with explicit demo response when no credentials are configured.
- Optional server-side model configuration; no key is embedded in Flutter.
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

For optional live generation, set `ORBIT_API_KEY` and `ORBIT_MODEL` on the **backend process** without committing them. The model integration has not been exercised with live credentials; demo mode is sufficient to verify the API contract. Never expose this development server publicly: authentication, rate limiting, privacy controls and persistence must be implemented before production.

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
- Voice assistant and task management.
- Device builds, end-to-end tests and accessibility review.

The visual design is inspired by the original Orbit AI portfolio mockup. No company source code, assets, or business logic are included.
