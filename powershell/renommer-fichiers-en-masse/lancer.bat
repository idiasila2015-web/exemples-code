@echo off
rem Lance l'exemple sous Windows (PowerShell est deja installe). Rien n'est touche en dehors du dossier bac_a_sable.
chcp 65001 >nul
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File renommer.ps1
pause
