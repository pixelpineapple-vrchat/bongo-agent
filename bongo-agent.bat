@echo off
title Bongo Agent
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0agent.ps1" %*
echo.
pause
