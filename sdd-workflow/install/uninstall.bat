@echo off
REM Double-click to uninstall the SDD toolkit. Your work is kept.
REM It will ask for the workspace directory, then ask you to confirm.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0uninstall.ps1"
echo.
pause
