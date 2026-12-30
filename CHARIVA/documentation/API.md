# CHARIVA C++ REST API

Self-contained C++17 HTTP server (`backend/main.cpp`, `backend/http_server.hpp`, `backend/json.hpp`, `backend/store.hpp`). Zero external dependencies beyond Winsock2 (or POSIX sockets on Linux/macOS).

## Run
- Default port: `8081` (override with arg `8082` or env `CHARIVA_API_PORT`).
- Build: `powershell -File CHARIVA/backend/build_backend.ps1` or CMake (`CMakeLists.txt`).

## Endpoints
Base URL: `http://localhost:8081`

| Method | Path | Description |
|---|---|---|
| GET | `/api/health` | Health check `{status:"ok"}` |
| GET | `/api/characters?search=&origin=` | List / filter characters |
| POST | `/api/characters` | Create character `{name, origin, era, emoji, traits, description, color}` |
| GET / PUT / PATCH / DELETE | `/api/characters/{id}` | Read, update or delete a character |
| GET | `/api/stories?characterId=` | List stories (optional filter by characterId) |
| POST | `/api/stories` | Create story `{characterId, title, content}` |
| GET / PUT / PATCH / DELETE | `/api/stories/{id}` | Read, update or delete a story |
| GET | `/api/favourites` | List favourites |
| POST | `/api/favourites` | Add favourite `{characterId}` |
| DELETE | `/api/favourites/{characterId}` | Remove favourite |
| POST | `/api/favourites/{characterId}/toggle` | Toggle favourite |
| GET / POST | `/api/bookmarks` | List or create bookmarks `{type, itemId, note}` (also accepts `storyId` / `characterId`) |
| GET / PUT / PATCH / DELETE | `/api/bookmarks/{id}` | Manage a bookmark |
| GET / POST | `/api/quizzes` | List or create quizzes `{title, characterId, questions:[{question, options[], answerIndex}]}` |
| GET / PUT / PATCH / DELETE | `/api/quizzes/{id}` | Manage a quiz |
| POST | `/api/quizzes/{id}/submit` | Grade quiz `{answers:[...]}` -> `{score, total, percentage}` |

CORS is enabled (`Access-Control-Allow-Origin: *`). Prompt 4 stores state in JSON (`CHARIVA_STATE_FILE`); Prompt 5 migrates persistence to SQLite.

## SQLite Persistence (Prompt 5)
All data is stored in SQLite (CHARIVA/database/chariva.db, schema in CHARIVA/database/schema.sql) across 7 tables: characters, stories, avourites, ookmarks, quizzes, user_preferences, quiz_scores. DB path configurable via env CHARIVA_DB.
- GET/PUT /api/preferences - read or merge user preferences (theme, fontScale, language, guestMode, notifications).
- GET /api/quiz-scores - list persisted quiz attempts; every POST /api/quizzes/{id}/submit records a score row.
