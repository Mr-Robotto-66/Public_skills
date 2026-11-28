@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0sync-network.ps1" %*
exit /b %errorlevel%
