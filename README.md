# Mood Tracker

Mobile app for daily self-reported mood entries, with a REST backend.

| Component | Path | Stack |
|-----------|------|-------|
| API | `mood-tracker-api/` | Python 3.11+, FastAPI, SQLAlchemy, SQLite, JWT |
| Mobile app | `mood_tracker/` | Flutter 3.35, Riverpod, sqflite, http, flutter_secure_storage |

## Requirements

- Flutter 3.35.x (Dart 3.9)
- For iOS/macOS: Xcode 26 or 27 with CocoaPods; minimum deployment targets iOS 15.0, macOS 12.0
- Python 3.11 or newer
- Android emulator, iOS simulator, or a phone on the same network as the API host
- Optional: VS Code with the Flutter and Python extensions

## Quick start (VS Code)

Open the repository root in VS Code, select a device in the status bar, then choose a
configuration in *Run and Debug* and press F5:

| Configuration | Target |
|---------------|--------|
| `API + App: Android emulator` | Android emulator |
| `API + App: iOS simulator / macOS` | iOS simulator or macOS desktop |
| `API + App: physical phone` | Phone on the local network (prompts for the host IP) |

On first launch the task `API: prepare environment` creates `mood-tracker-api/venv`, installs
dependencies and loads demo data.

## Manual setup

### API

```bash
cd mood-tracker-api
python3 scripts/bootstrap.py              # Windows: py -3 scripts\bootstrap.py
venv/bin/uvicorn app.main:app --reload    # Windows: venv\Scripts\uvicorn app.main:app --reload
```

Add `--host 0.0.0.0` when the app runs on a physical phone.

- Health check: http://127.0.0.1:8000/
- OpenAPI docs: http://127.0.0.1:8000/docs
- Database file: `mood-tracker-api/mood_tracker.db`

Reset demo data:

```bash
venv/bin/python scripts/seed_synthetic_data.py --reset
```

### Mobile app

```bash
cd mood_tracker
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000     # Android emulator
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000    # iOS simulator / macOS
flutter run --dart-define=API_BASE_URL=http://<host-ip>:8000    # physical phone
```

Supported targets: Android, iOS, macOS. Web and Windows/Linux desktop are not supported.

On iOS, run on a simulator or device with `flutter run` (or F5 in VS Code).
`flutter build ios --simulator` fails with Flutter 3.35.x and Xcode 27; use a newer Flutter for that command.

## Demo accounts

`p01@study.example` … `p06@study.example`, password `demo1234`.

## Tests

```bash
cd mood_tracker
flutter analyze
flutter test
flutter test integration_test    # requires a running device or simulator
```

## Configuration

| Variable | Default | Used by |
|----------|---------|---------|
| `SECRET_KEY` | development value | API |
| `DATABASE_URL` | `sqlite:///./mood_tracker.db` | API |
| `ACCESS_TOKEN_EXPIRE_MINUTES` | `30` | API |
| `REFRESH_TOKEN_EXPIRE_DAYS` | `7` | API |
| `API_BASE_URL` (`--dart-define`) | `http://10.0.2.2:8000` | Mobile app |

## Project dossier and CI (C08)

- Project documentation for the C08 "Later Years" brief: [`dossier/`](dossier/README.md).
- Agent instructions: [`AGENTS.md`](AGENTS.md).
- CI: `.github/workflows/ci.yml` (Flutter analyze, architecture rule, all tests incl. golden on Ubuntu; API smoke test).
- Golden reference images were regenerated on Linux (Flutter 3.35.7) to match CI; the old images
  differed only in text anti-aliasing (0.32% of pixels, see dossier/03).
- To reproduce the session-expiry scenario, start the API with `ACCESS_TOKEN_EXPIRE_MINUTES=1`
  and run `bash dossier/evidence/verify_api.sh`.
