@echo off
rem Lance l'exemple avec le bash fourni par Git pour Windows (https://git-scm.com).
setlocal
cd /d "%~dp0"
chcp 65001 >nul
set "BASH="
for /f "delims=" %%g in ('where git 2^>nul') do if not defined BASH if exist "%%~dpg..\bin\bash.exe" set "BASH=%%~dpg..\bin\bash.exe"
if not defined BASH if exist "%ProgramFiles%\Git\bin\bash.exe" set "BASH=%ProgramFiles%\Git\bin\bash.exe"
if not defined BASH (echo Git est introuvable : installez-le depuis https://git-scm.com & pause & exit /b 1)
"%BASH%" annuler_commit.sh
if not "%1"=="auto" pause
