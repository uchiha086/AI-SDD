@echo off
REM Double-click to run the code quality gate.
REM It will ask for the service dir and requirement id.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0hooks\post-codegen-gate.ps1"
echo.
pause
