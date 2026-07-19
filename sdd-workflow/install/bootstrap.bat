@echo off
REM Double-click to install the SDD toolkit into a workspace.
REM It will ask for the workspace directory (press Enter for Desktop\sdd-workspace).
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0bootstrap.ps1"
echo.
pause
