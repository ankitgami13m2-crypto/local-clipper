@echo off
cd /d "%~dp0"
if not exist ".venv\Scripts\python.exe" (
  echo The app environment is missing. Run setup_windows.bat first.
  pause
  exit /b 1
)
".venv\Scripts\python.exe" -m clipper
if errorlevel 1 pause
