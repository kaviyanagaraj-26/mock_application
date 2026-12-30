@echo off
setlocal EnableExtensions
pushd "%~dp0"
set "ROOT=%CD%"

echo [CHARIVA] Starting backend and frontend...
call "%ROOT%\START_BACKEND.bat" 8081
if errorlevel 1 (
  echo [CHARIVA] Failed to start backend.
  popd
  exit /b 1
)

call "%ROOT%\START_FRONTEND.bat" 8080
if errorlevel 1 (
  echo [CHARIVA] Failed to start frontend.
  popd
  exit /b 1
)

echo [CHARIVA] App is running:
echo   Web preview : http://localhost:8080
echo   Backend API : http://localhost:8081/api/health

if /I not "%NO_BROWSER%"=="1" (
  start "" "http://localhost:8080"
)

popd
exit /b 0
