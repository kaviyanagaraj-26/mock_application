<p align="center">
  <img src="docs/branding/chariva_icon.png" width="160" alt="CHARIVA Cultural Heritage App Logo" />
</p>

<h1 align="center">CHARIVA - Timeless Stories of Bharat &amp; the World</h1>

## 1. Application Name
**CHARIVA - Timeless Stories of Bharat & the World**

CHARIVA is a cross-platform folklore and cultural storytelling mobile/web application that brings together legendary characters from Indian mythology, epics and folklore and from world traditions in one beautifully illustrated, easy-to-use app.

## 2. Application ID
- **Android Package / Application ID:** com.chariva.chariva
- **Version:** 1.0.0 (Build 1, ersionCode 1)
- **Platform targets:** Android (minSdk 24 / Android 7.0, targetSdk 36 / Android 16), Web (Flutter web release)

## 3. Application Features
- **Welcome & Guest Entry:** Cultural mandala welcome screen with one-tap **Continue as Guest** (no login required) and persistent guest name editing.
- **Home Dashboard:** Branded CHARIVA hero banner, quick navigation, offline-ready status and featured/trending character discovery.
- **39 Illustrated Characters:** 34 Indian mythology/epic/folklore characters and 5 world folklore characters with custom portraits, origin, category and rich storytelling content.
- **Character Detail Pages:** Full story, cultural significance, key facts, symbols, moral, illustration variants, and reading controls (font size / comfortable reading).
- **Search, Categories & Filters:** Search by name, origin or keyword; browse by cultural category (Mythology, Epics, Folklore, World) and open matching character cards instantly.
- **Favourites & Bookmarks:** Save favourite characters and bookmark characters/stories for quick return in the Saved Collection.
- **Saved Collection & Offline Library:** Dedicated Saved screen with offline-accessible cached story text/character snapshots; "Work Offline" toggle and connectivity indicator for reading without internet.
- **Culture & Legends Quiz:** Category-based 10-question quizzes with instant feedback, score history, replay, and server-side grading through the C++ REST API.
- **Guest Profile & Settings:** Dark/warm theme, font scale, language preference, notification toggles, saved activity, quiz history, reset preferences, and Backend Server (C++ REST API) configuration.
- **About & App Version (inside APK):** Settings shows live app version/build (1.0.0 (Build 1)), package ID, your phone's Android version and supported Android range.
- **Two-Way Backend Sync:** Background serialized sync pushes local favourites/bookmarks/preferences/quiz results to the C++ SQLite backend and merges server records without data loss; works offline when backend is unavailable.
- **C++17 + SQLite REST Backend:** Local/cloud-hostable backend exposing /api/health, characters, favourites, bookmarks, quiz submit/history and preferences endpoints.
- **Custom Cultural Branding:** Gold lotus-inside-temple-arch rangoli mandala launcher icon, Android adaptive/themed icons, maroon launch splash, and Indian cultural UI (rangoli, toran, lotus motifs, warm palette).
- **Easy Distribution:** Universal Android APK (arm64-v8a, armeabi-v7a, x86_64), versioned APK, ZIP package for APK-blocking browsers, HTTPS GitHub Release links, QR download page, and one-click Windows launchers.

## 4. End Users
- **Students and young learners** exploring Indian and world folklore, mythology and moral stories in an engaging visual format.
- **Parents and families** looking for culturally rich, child-friendly storytelling content to read together.
- **Teachers and educators** using character stories, cultural context and quizzes as classroom learning aids.
- **Culture and heritage enthusiasts** who want quick access to legends from Bharat and around the world.
- **General mobile users** who want an offline-capable story app that works on almost any Android phone (Android 7.0+).

## 5. Technical Flow
1. **App launch:** Android launcher opens com.chariva.chariva.MainActivity (Flutter embedding v2). The Flutter app boots from lib/main.dart, initializes AppState and loads persisted local data (guest name, preferences, favourites, bookmarks, quiz history, cached offline library).
2. **Welcome / guest entry:** WelcomePage shows the CHARIVA cultural welcome screen. User taps **Continue as Guest** (or edits guest name) and enters HomePage.
3. **Content rendering:** HomePage reads the bundled 39-character catalog from lib/data/characters_data.dart (and bundled portrait assets in ssets/images/) and renders search, category filters, featured characters and navigation cards.
4. **Character exploration:** Selecting a character opens CharacterDetailPage, which displays portrait, origin/category, story, cultural significance, facts, symbols and moral. User actions (favourite/bookmark/view) update AppState.
5. **Local persistence & offline mode:** AppState persists user data through the platform storage layer (local_store_io.dart on mobile/desktop, web-safe store on web). OfflineLibrary caches character/story snapshots so Saved/reading flows work without internet.
6. **Quiz flow:** QuizPage loads category questions, accepts answers, computes/shows results, stores quiz history locally, and can submit answers to backend POST /api/quizzes/<id>/submit for server-side scoring.
7. **Backend sync (two-way):** AppSync/ApiService send local changes to the C++ REST API (/api/favourites, /api/bookmarks, /api/preferences, /api/quizzes/results) and pull/merge server records (/api/characters, /api/quiz-scores, /api/preferences?user=guest). Sync is serialized, non-blocking and falls back gracefully when offline.
8. **C++ REST backend:** chariva_backend.exe (main.cpp + http_server.hpp + db_store.hpp) serves JSON APIs on port 8081 (configurable PORT/CHARIVA_API_PORT) and stores data in SQLite (CHARIVA/database/chariva.db, schema/seed SQL). Health endpoint: GET /api/health.
9. **Web preview / deployment:** Flutter web release is built to CHARIVA/build/web and served locally by preview.js (START_FRONTEND.bat/START_APP.bat). Backend can be containerized via Dockerfile and deployed behind HTTPS using ender.yaml / Caddyfile.
10. **Android packaging:** Flutter Android release builds a universal signed APK (com.chariva.chariva, v1.0.0+1, minSdk 24, targetSdk 36, arm64-v8a/armeabi-v7a/x86_64). The APK is distributed as direct APK and ZIP via GitHub Releases and the GitHub Pages QR download page.

---

CHARIVA is a cross-platform folklore and cultural storytelling app built with **Flutter** (Dart frontend) and a **C++17 + SQLite** REST backend. It features 39 legendary characters from Indian and world traditions, illustrated portraits, cultural lore, quizzes, offline support, and two-way cloud/local backend synchronisation.

- Repository: https://github.com/kaviyanagaraj-26/mock_application

---

## Download the Android App (Ready to Install)

| Resource | Link |
| --- | --- |
| **Public APK Download Page (QR destination)** | https://kaviyanagaraj-26.github.io/mock_application/ |
| **Versioned APK Download (HTTPS)** | https://github.com/kaviyanagaraj-26/mock_application/releases/download/v1.0.0/CHARIVA-Android-v1.0.0.apk |
| **APK inside ZIP (~24.6 MB, for browsers that block `.apk`)** | https://github.com/kaviyanagaraj-26/mock_application/releases/download/v1.0.0/CHARIVA-Android-v1.0.0.zip |
| **Direct APK Download (original filename)** | https://github.com/kaviyanagaraj-26/mock_application/releases/download/v1.0.0/chariva-release.apk |
| **Repository APK binary** | [`CHARIVA/release/chariva-release.apk`](CHARIVA/release/chariva-release.apk) |
| **GitHub Release page** | https://github.com/kaviyanagaraj-26/mock_application/releases/tag/v1.0.0 |

### Scan QR Code to Open the APK Download Page on Any Phone

![CHARIVA APK Download QR Code](docs/apk-qr-code.png)

QR target URL: `https://kaviyanagaraj-26.github.io/mock_application/` (verified HTTPS `200`; QR payload decoded and verified).

### Compatible with All Modern Android Phones

- **Minimum Android:** Android 7.0 (API 24, `minSdkVersion 24`) through Android 16 (`targetSdkVersion 36`) - covers ~99.6% of active Android devices.
- **Universal APK (all CPU architectures):** contains `arm64-v8a`, `armeabi-v7a` (32-bit ARM phones) and `x86_64` - one file installs on Samsung, Xiaomi/Redmi/Poco, OnePlus, Realme, Vivo, Oppo, Pixel, Motorola and tablets.
- **Size:** ~51.6 MB direct APK (`CHARIVA-Android-v1.0.0.apk`) or ~24.6 MB ZIP package (`CHARIVA-Android-v1.0.0.zip`). **Package ID:** `com.chariva.chariva`. **Version inside APK:** `1.0.0 (Build 1)`.
- **Tested on a live Android device OS:** installed via `adb install` and launched successfully on an Android 15 (API 35) emulator.
- **Custom heritage launcher icon & splash cover:** gold sacred lotus inside a South Indian temple mandapa arch encircled by a rangoli mandala on deep maroon. Applied to legacy launcher icons, Android adaptive icons (circle/squircle masks safe zone verified), Android 13+ themed monochrome icons, Android 12+ native splash screen and pre-Android 12 launch splash screen. Reproducible with `scripts/generate_app_icon.ps1`.
- **Version info inside the APK:** open **Settings (Guest Profile & Settings) → About & App Version** to see App Version `1.0.0 (Build 1)`, package ID `com.chariva.chariva`, your phone's live Android version (e.g. `Android 15 (API 35)`), and supported Android range (`Min Android 7.0 (API 24) • Target Android 16 (API 36)`).

#### Install Steps on Any Android Phone

1. Open https://kaviyanagaraj-26.github.io/mock_application/ on your phone (or scan the QR above) and tap **Download Android APK** (`CHARIVA-Android-v1.0.0.apk`).
   - If your browser or messaging app blocks `.apk` files, tap **Download APK in ZIP** (`CHARIVA-Android-v1.0.0.zip`) instead, then open the ZIP in your phone's **Files** app and tap **Extract**. The APK and install instructions (`READ-ME-INSTALL.txt`) are inside.
2. Open the downloaded `.apk` file from your notifications or **Files** app. (If Chrome warns "file might be harmful", tap **Download anyway**.)
3. When Android asks, enable **Install unknown apps** for your browser/file manager, go back and tap **Install**.
4. Alternatively with USB debugging enabled, run: `adb install -r CHARIVA-Android-v1.0.0.apk`.

#### Connecting the Mobile App to the Backend

- The app works **offline out of the box** (all characters, portraits and cached stories are bundled).
- To sync favourites, bookmarks, preferences and quizzes with the C++ backend, open **Settings -> Backend Server (C++ REST API)** and set the URL for your network:
  - **Android emulator on your PC:** `http://10.0.2.2:8081` (default on Android).
  - **Physical phone on the same Wi-Fi as your PC:** `http://<PC-LAN-IP>:8081` (for this machine, `http://192.168.1.7:8081`; allow `chariva_backend.exe` through Windows Firewall). Local/LAN HTTP is permitted by `network_security_config.xml`.
  - **Public HTTPS backend:** `https://<your-hosted-domain>` (see Deployment below). Tap **Save URL** then **Sync Now**.

---

## One-Click Windows Launchers

Run these `.bat` files from the repository root (double-click in Explorer or run in `cmd`/PowerShell):

| Script | What it does |
| --- | --- |
| [`START_APP.bat`](START_APP.bat) | Starts C++ backend on port `8081` and Flutter web preview on port `8080`, then opens `http://localhost:8080` in your browser (set `NO_BROWSER=1` to skip browser). |
| [`STOP_APP.bat`](STOP_APP.bat) | Stops only CHARIVA's backend and preview server processes safely (by PID files, executable path and port owner) without touching other apps. |
| [`START_BACKEND.bat`](START_BACKEND.bat) | Builds `chariva_backend.exe` if missing and starts it on port `8081` (or optional custom port argument). Detects if already running. |
| [`START_FRONTEND.bat`](START_FRONTEND.bat) | Builds Flutter web release if missing and serves it via `preview.js` on port `8080` (or optional custom port argument). |

- **Live Preview URL:** http://localhost:8080
- **Live Backend Health URL:** http://localhost:8081/api/health -> `{"service":"chariva-api","status":"ok"}`

---

## Features

- **Welcome & Guest Entry:** Indian cultural mandala welcome screen with one-tap **Continue as Guest** and persistent guest name editing.
- **39 Illustrated Characters:** 34 Indian mythology/epic/folklore characters + 5 world folklore characters with custom portraits, lore, cultural background, facts, symbols and morals.
- **Search, Categories & Detail Pages:** Search by name, origin or keyword; filter by cultural categories; detailed character pages with illustration variants, favourites and story bookmarks.
- **Saved Collection & Offline Library:** Favourite characters, bookmarked characters/stories cached locally for offline reading with full text; **Work Offline** toggle and connectivity status.
- **Culture & Legends Quiz:** Category-based 10-question quizzes with instant feedback, score history, replay, and server-side grading via `/api/quizzes/<id>/submit`.
- **Guest Profile & Settings:** Theme (dark/warm), font scale, language, notification preferences, reset preferences, saved activity, quiz history and Backend Server sync controls.
- **Two-Way C++ Backend Sync:** Serialized background sync queue pushing local favourites/bookmarks/preferences/quizzes to SQLite and merging server records without data loss; graceful offline fallback when backend is unreachable.
- **Premium Indian Cultural UI:** Rangoli, toran and lotus motifs, arch frames, ornament dividers, entrance fades and warm Indian palette.

---

## Project Structure

| Path | Purpose |
| --- | --- |
| `CHARIVA/frontend/` | Flutter app (`lib/`), widget & integration tests (`test/`), `pubspec.yaml`, canonical Android project (`android/`) |
| `CHARIVA/frontend/lib/services/` | `api_service.dart` (HTTP REST client), `app_sync.dart` (sync orchestrator), `connectivity_service.dart` |
| `CHARIVA/frontend/lib/state/` | `app_state.dart` (app state + persistence + sync hooks), `offline_library.dart` (offline snapshots) |
| `CHARIVA/frontend/lib/pages/` | Welcome, Home, Detail, Saved Collection, Quiz, Guest Profile & Settings pages |
| `CHARIVA/frontend/android/` | Canonical Android Gradle project (`minSdk 24`, universal release build, network security config) |
| `CHARIVA/backend/` | C++17 REST server (`main.cpp`, `http_server.hpp`, `db_store.hpp`, `json.hpp`), `build_backend.ps1`, `CMakeLists.txt` |
| `CHARIVA/database/` | SQLite database (`chariva.db`), schema and seed SQL (`schema.sql`, `seed_indian.sql`, `characters_seed.json`) |
| `CHARIVA/release/` | Ready-to-distribute universal Android release APK (`chariva-release.apk`) |
| `CHARIVA/build/web/` | Compiled Flutter release web app served by `preview.js` |
| `CHARIVA/documentation/` | [API.md](CHARIVA/documentation/API.md), [DEPLOYMENT.md](CHARIVA/documentation/DEPLOYMENT.md), [README.md](CHARIVA/documentation/README.md) |
| `scripts/` | PowerShell launcher/stop helpers and Node.js CDP screenshot script (`capture_screenshots.js`) |
| `docs/` | QR code (`apk-qr-code.png`), GitHub Pages download page (`download-page/index.html`), verified screenshots (`screenshots/`) |
| `Dockerfile`, `render.yaml`, `Caddyfile` | Cloud/HTTPS backend deployment configuration |

---

## Running Locally (Manual Commands)

Prerequisites: Flutter SDK (`C:\src\flutter` on this machine), `g++` (MSYS2 UCRT64), Node.js (for preview), Python not required. JDK 17 + Android SDK for APK builds.

### 1. Backend (C++17)

```powershell
# Build (outputs CHARIVA/build/chariva_backend.exe)
powershell -ExecutionPolicy Bypass -File CHARIVA\backend\build_backend.ps1

# Run on port 8081 with database in CHARIVA/database/chariva.db
.\CHARIVA\build\chariva_backend.exe 8081 "$PWD\CHARIVA\database\chariva.db"
```

Environment variables supported by the backend:
- `PORT` (highest priority, used by cloud hosts), `CHARIVA_API_PORT` (default `8081`)
- `CHARIVA_DB` (SQLite file path; schema is auto-created and seeded if `characters` is empty)

### 2. Flutter Web Build & Preview

```powershell
cd CHARIVA\frontend
flutter pub get
flutter build web --release --no-wasm-dry-run --output=..\build\web
cd ..\..
node preview.js   # serves http://localhost:8080
```

---

## Building the Release APK (All Android Phones)

```powershell
$env:JAVA_HOME = "C:\Program Files\Microsoft\jdk-17.0.21.103-hotspot"
flutter config --android-sdk "$env:LOCALAPPDATA\Android\Sdk"
cd CHARIVA\frontend
flutter build apk --release
# Output: build\app\outputs\flutter-apk\app-release.apk
```

- Produces the **universal fat APK** with all ABIs (`arm64-v8a`, `armeabi-v7a`, `x86_64`) by default (do **not** pass `--split-per-abi` for the single universal download file).
- Optionally bake in a public HTTPS backend at build time:
  `flutter build apk --release --dart-define=CHARIVA_API_URL=https://your-backend-domain.com`

### Online / HTTPS Backend Deployment (P20)

The backend is self-contained in a multi-stage `Dockerfile` (Ubuntu 22.04, `g++` + `libsqlite3`, non-root user, `/api/health` healthcheck) and ready to host on Render, Railway, Fly.io or any VPS with Caddy automatic HTTPS.

- Full step-by-step guide: [CHARIVA/documentation/DEPLOYMENT.md](CHARIVA/documentation/DEPLOYMENT.md)
- REST API reference: [CHARIVA/documentation/API.md](CHARIVA/documentation/API.md)
- Live deploy hosting to Render/Cloud Run requires your own cloud account; the repo includes `render.yaml` and `Dockerfile` so deployment is one Blueprint/Docker click.

---

## Testing

43 automated tests covering welcome, dashboard, search, categories, character detail, saved collections, offline library, settings, quizzes, and full two-way REST backend integration (with a stateful mock backend):

```powershell
cd CHARIVA\frontend
flutter test --no-pub
```

Regenerate real browser screenshots (launches headless Chrome via DevTools Protocol and drives real Flutter controls):

```powershell
node scripts/capture_screenshots.js
```

---

## Screenshots

### Android App Running on Android 15 (Emulator)

| Android Welcome Screen | Android Home After Guest Entry |
| --- | --- |
| ![Android Welcome](docs/screenshots/android/android_welcome.png) | ![Android Home](docs/screenshots/android/android_home.png) |

### Flutter Web Screens

| Screen | Screenshot |
| --- | --- |
| Welcome & Guest Entry | ![Welcome](docs/screenshots/01_welcome.png) |
| Home Dashboard | ![Home Dashboard](docs/screenshots/02_home_dashboard.png) |
| Character Detail (Mulan) | ![Character Detail](docs/screenshots/03_character_detail.png) |
| Culture & Legends Quiz | ![Quiz](docs/screenshots/04_quiz.png) |
| Saved Collection (Offline) | ![Saved Collection](docs/screenshots/05_saved_collection.png) |
| Guest Profile & Backend Settings | ![Settings](docs/screenshots/06_settings.png) |
| Wide Desktop Dashboard | ![Desktop Dashboard](docs/screenshots/07_desktop_dashboard.png) |
