@echo off
rem Installs Smart Window Tweaks into Firefox on Windows. See README.md.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install-windows.ps1" %*
pause
