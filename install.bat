@echo off
REM Install Bongo Agent on Windows - then just type: bongo-agent
echo Installing Bongo Agent...

where python >nul 2>nul
if %errorlevel% neq 0 (
  echo Python not found. Install it from https://www.python.org/downloads/
  echo IMPORTANT: tick "Add Python to PATH" during install.
  pause
  exit /b 1
)

set INSTALL_DIR=%LOCALAPPDATA%\BongoAgent
if not exist "%INSTALL_DIR%" mkdir "%INSTALL_DIR%"
copy /Y "%~dp0agent.py" "%INSTALL_DIR%\agent.py" >nul

> "%INSTALL_DIR%\bongo-agent.bat" echo @echo off
>> "%INSTALL_DIR%\bongo-agent.bat" echo title Bongo Agent
>> "%INSTALL_DIR%\bongo-agent.bat" echo python "%INSTALL_DIR%\agent.py" %%*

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
