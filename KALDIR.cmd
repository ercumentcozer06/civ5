@echo off
chcp 65001 >nul
title Civ 5: Dunya 2026 kaldirma
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0araclar\kaldir.ps1"
echo.
pause
