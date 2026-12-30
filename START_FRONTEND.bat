@echo off
setlocal EnableExtensions
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\launchers.ps1" -Action Frontend %1
exit /b %ERRORLEVEL%
