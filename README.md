# FUNDORA

Flutter frontend paired with a C++20 + SQLite3 backend and CMake build configuration.

## Project Structure
- `frontend/` — Flutter application (`fundora`, configured for Android, Web, and Windows).
- `backend/` — C++20 core library (`fundora_core`), HTTP/1.1 API server (`fundora_backend`), and CTest suite (`fundora_database_test`).
- `database/` — SQLite schema (`schema.sql`), sample seed data (`seed.sql`), and migrations (`migrations/`).
- `assets/` — Shared static assets (`images/`, `icons/`, `fonts/`, `data/app_config.json`).
- `CMakeLists.txt` — Root CMake configuration linking backend, tests, asset sync, and database initialization.

## Quick Start

### 1. Configure & Build C++ Backend (CMake + Ninja)
```powershell
cmake -B build -G Ninja
cmake --build build
ctest --test-dir build --output-on-failure
```

### 2. Run the C++ Backend
```powershell
.\build\backend\fundora_backend.exe --db database/fundora.db --schema database/schema.sql --seed database/seed.sql --port 8080
```
Endpoints:
- `GET http://127.0.0.1:8080/health`
- `GET http://127.0.0.1:8080/api/campaigns`

### 3. Verify & Run the Flutter Frontend
```powershell
cd frontend
flutter analyze
flutter test
flutter run
```
