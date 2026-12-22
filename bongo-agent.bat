@echo off
title Bongo Agent
cd /d "%~dp0"
if exist bongo-agent.exe (
  bongo-agent.exe
) else (
  python agent.py
)
echo.
pause
