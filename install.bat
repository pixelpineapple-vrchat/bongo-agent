@echo off
REM Install Bongo Agent on Windows - NO Python needed.
REM After installing, just type: bongo-agent
echo Installing Bongo Agent (no Python needed)...

set INSTALL_DIR=%LOCALAPPDATA%\BongoAgent
if not exist "%INSTALL_DIR%" mkdir "%INSTALL_DIR%"
copy /Y "%~dp0agent.ps1" "%INSTALL_DIR%\agent.ps1" >nul

> "%INSTALL_DIR%\bongo-agent.bat" echo @echo off
>> "%INSTALL_DIR%\bongo-agent.bat" echo title Bongo Agent
>> "%INSTALL_DIR%\bongo-agent.bat" echo powershell -NoProfile -ExecutionPolicy Bypass -File "%INSTALL_DIR%\agent.ps1" %%*

REM Add install folder to your PATH so "bongo-agent" works in any cmd
echo %PATH% | find /I "%INSTALL_DIR%" >nul
if %errorlevel% neq 0 (
  setx PATH "%PATH%;%INSTALL_DIR%" >nul
  echo Added Bongo Agent to PATH.
)

echo.
echo Done! Close this window, open a NEW cmd, and type:
echo   bongo-agent
pause
