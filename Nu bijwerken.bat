@echo off
title Vrielink TV bijwerken
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0systeem\bijwerken.ps1" -geenstart
echo.
echo Klaar. De tv neemt het binnen 15 minuten over.
pause
