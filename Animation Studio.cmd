@echo off
setlocal
powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0tools\run.ps1" -AnimationStudio %*
exit /b %errorlevel%
