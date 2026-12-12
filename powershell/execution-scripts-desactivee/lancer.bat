@echo off
rem Lance l'exemple sous Windows. -ExecutionPolicy Bypass ne vaut QUE pour cette fenetre : la strategie du PC ne change pas.
chcp 65001 >nul
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File verifier.ps1
pause
