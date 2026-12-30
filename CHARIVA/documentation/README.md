# CHARIVA Documentation

CHARIVA is a mobile app for traditional story characters from world folklore.
Frontend: Flutter (Dart). Backend: C++17. Database: SQL schema + JSON seed.

## Folder Structure
| Folder | Purpose |
|---|---|
| `CHARIVA/frontend/` | Flutter app (`lib/main.dart`), tests, web config |
| `CHARIVA/backend/` | C++17 backend (`main.cpp`, `CMakeLists.txt`) supporting `list`, `get <id>`, `search <query>` |
| `CHARIVA/database/` | `schema.sql` (characters, favorites tables + seed rows) and `characters_seed.json` |
| `CHARIVA/assets/` | Shared data (`assets/data/characters.json`) and fonts (`assets/fonts/`) |
| `CHARIVA/images/` | Character SVG illustrations (`character_1.svg` ... `character_6.svg`) |
| `CHARIVA/android/` | Android native project (`AndroidManifest.xml`, Gradle files, Kotlin MainActivity) |
| `CHARIVA/documentation/` | Architecture, setup and API notes |
| `CHARIVA/build/` | Compiled web output (`build/web`), scripts (`build/scripts/build_all.ps1`) |

## Run Preview
`http://localhost:8080` is served by root `preview.js` (Node.js) from `CHARIVA/build/web`.

## Build
Run `powershell -File CHARIVA/build/scripts/build_all.ps1` to build Flutter web into `CHARIVA/build/web` and compile the C++ backend.
