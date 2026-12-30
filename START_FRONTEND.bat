@echo off
setlocal EnableExtensions
pushd "%~dp0"
set "PORT=%~1"
if "%PORT%"=="" set "PORT=8080"
set "ROOT=%CD%"

curl.exe --noproxy "*" -s -o NUL -w "%%{http_code}" --max-time 2 "http://127.0.0.1:%PORT%/" > "%TEMP%\chv_web_%PORT%.txt" 2>NUL
set /p CHK=<"%TEMP%\chv_web_%PORT%.txt"
del /q "%TEMP%\chv_web_%PORT%.txt" >NUL 2>NUL
if "%CHK%"=="200" (
  echo [CHARIVA] Frontend preview already running at http://localhost:%PORT%/
  popd
  exit /b 0
)

if not exist "%ROOT%\CHARIVA\build\web\index.html" (
  echo [CHARIVA] Building Flutter web release...
  pushd "%ROOT%\CHARIVA\frontend"
  call flutter build web --release --no-wasm-dry-run --output="%ROOT%\CHARIVA\build\web"
  if errorlevel 1 (
    popd
    echo [CHARIVA] Web build failed.
    popd
    exit /b 1
  )
  popd
)

echo [CHARIVA] Starting web preview server on port %PORT%...
if "%PORT%"=="8080" (
  start "CHARIVA Frontend (8080)" /min cmd /c "set PORT=8080 && node ""%ROOT%\preview.js"""
) else (
  start "CHARIVA Frontend (%PORT%)" /min cmd /c "set PORT=%PORT% && node ""%ROOT%\preview.js"""
)

set /a TRIES=0
:wait_front
set /a TRIES+=1
ping -n 2 127.0.0.1 >NUL
curl.exe --noproxy "*" -s -o NUL -w "%%{http_code}" --max-time 2 "http://127.0.0.1:%PORT%/" > "%TEMP%\chv_web_%PORT%.txt" 2>NUL
set /p CHK=<"%TEMP%\chv_web_%PORT%.txt"
del /q "%TEMP%\chv_web_%PORT%.txt" >NUL 2>NUL
if "%CHK%"=="200" (
  echo [CHARIVA] Frontend ready at http://localhost:%PORT%/
  popd
  exit /b 0
)
if %TRIES% LSS 25 goto wait_front
echo [CHARIVA] Frontend preview did not start on port %PORT%.
popd
exit /b 1
