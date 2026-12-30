@echo off
setlocal EnableExtensions
pushd "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%CD%\scripts\stop_chariva.ps1"
popd
exit /b 0
