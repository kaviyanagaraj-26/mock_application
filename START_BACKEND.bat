@echo off
setlocal EnableExtensions
pushd "%~dp0"
set "PORT=%~1"
if "%PORT%"=="" set "PORT=8081"
set "ROOT=%CD%"
set "EXE=%ROOT%\CHARIVA\build\chariva_backend.exe"
set "DB=%ROOT%\CHARIVA\database\chariva.db"

curl.exe --noproxy "*" -s -o NUL -w "%%{http_code}" --max-time 2 "http://127.0.0.1:%PORT%/api/health" > "%TEMP%\chv_health_%PORT%.txt" 2>NUL
set /p CHK=<"%TEMP%\chv_health_%PORT%.txt"
del /q "%TEMP%\chv_health_%PORT%.txt" >NUL 2>NUL
if "%CHK%"=="200" (
  echo [CHARIVA] Backend already running and healthy on http://localhost:%PORT%
  popd
  exit /b 0
)

if not exist "%EXE%" (
  echo [CHARIVA] Building C++ backend...
  powershell -NoProfile -ExecutionPolicy Bypass -File "%ROOT%\CHARIVA\backend\build_backend.ps1"
  if errorlevel 1 (
    echo [CHARIVA] Backend build failed.
    popd
    exit /b 1
  )
)

if not exist "%DB%" (
  echo [CHARIVA] SQLite database will be created and seeded at %DB%
)

echo [CHARIVA] Starting backend on port %PORT%...
start "CHARIVA Backend (%PORT%)" /min "%EXE%" %PORT% "%DB%"

set /a TRIES=0
:wait_backend
set /a TRIES+=1
ping -n 2 127.0.0.1 >NUL
curl.exe --noproxy "*" -s -o NUL -w "%%{http_code}" --max-time 2 "http://127.0.0.1:%PORT%/api/health" > "%TEMP%\chv_health_%PORT%.txt" 2>NUL
set /p CHK=<"%TEMP%\chv_health_%PORT%.txt"
del /q "%TEMP%\chv_health_%PORT%.txt" >NUL 2>NUL
if "%CHK%"=="200" (
  echo [CHARIVA] Backend ready at http://localhost:%PORT% - health OK
  popd
  exit /b 0
)
if %TRIES% LSS 30 goto wait_backend
echo [CHARIVA] Backend did not become healthy on port %PORT%.
popd
exit /b 1
