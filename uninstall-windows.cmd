@echo off
rem Removes Smart Window Tweaks from Firefox on Windows. See README.md.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install-windows.ps1" -Uninstall %*
pause
