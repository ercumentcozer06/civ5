@echo off
chcp 65001 >nul
title Civ 5: Dunya 2026 kurulumu
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0araclar\kur.ps1"
echo.
pause
