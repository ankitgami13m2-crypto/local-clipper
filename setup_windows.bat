@echo off
rem Guided setup. It lists every download and asks before each step.
cd /d "%~dp0"
where py >nul 2>nul && (py -3 scripts\setup_env.py %*) || (python scripts\setup_env.py %*)
pause
