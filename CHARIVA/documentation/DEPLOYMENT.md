# Deploying the CHARIVA Backend Publicly over HTTPS

The C++ backend uses SQLite, supports both Windows and Linux, and creates/seeds its database automatically on startup when `characters` is empty.

## Server environment variables

| Variable | Purpose | Default |
| --- | --- | --- |
| `PORT` | Cloud host injected port (takes highest precedence) | `8081` |
| `CHARIVA_API_PORT` | Local port override | `8081` |
| `CHARIVA_DB` | SQLite file path | `chariva.db` |

The server binds `0.0.0.0` (all interfaces) with permissive CORS headers, so browsers, Android and iOS clients can call it directly.

## Option A: Render (free tier, automatic HTTPS)

1. Push this repository to GitHub (already configured).
2. In Render dashboard choose **New -> Blueprint** and select this repo. Render reads `render.yaml` + `Dockerfile`.
3. Or create a **Web Service** manually:
   - Runtime: `Docker`
   - Dockerfile path: `./Dockerfile`, context: `.`
   - Health check path: `/api/health`
   - Add a Persistent Disk mounted at `/var/data` with `CHARIVA_DB=/var/data/chariva.db` so favourites/bookmarks/scores survive restarts (without a disk the DB resets when the container restarts).
4. Render gives you `https://chariva-api-xxxx.onrender.com` automatically.

## Option B: Docker on any VPS / Cloud Run / Fly.io

```bash
docker build -t chariva-api .
docker run -d -p 8080:8080 -e PORT=8080 -e CHARIVA_DB=/data/chariva.db -v chariva_data:/data chariva-api
```

## Option C: VPS with automatic HTTPS (Caddy)

1. Run backend locally on the VPS: `CHARIVA_API_PORT=8081 ./chariva_backend` (see `Caddyfile`).
2. Point a domain `A` record to the VPS and run `caddy run --config Caddyfile` (set `DOMAIN` env var, e.g. `DOMAIN=api.yourdomain.com`). Caddy provisions a free Let's Encrypt TLS certificate automatically.

## Connecting the Flutter app to the HTTPS backend

- **At build time (recommended for release APK):**
  `flutter build apk --release --dart-define=CHARIVA_API_URL=https://your-backend-domain.com`
- **At runtime (no rebuild needed):** open **Settings -> Backend Server (C++ REST API)**, enter `https://your-backend-domain.com`, tap **Save URL** and **Sync Now**.
- Local defaults remain `http://127.0.0.1:8081` (web/Windows/iOS simulator) and `http://10.0.2.2:8081` (Android emulator).

## Verification

```bash
curl https://your-backend-domain.com/api/health
# -> {"service":"chariva-api","status":"ok"}
```
