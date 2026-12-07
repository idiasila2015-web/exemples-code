@echo off
rem Lance l'exemple sous Windows. Prérequis : SDK .NET 9 (gratuit) https://dotnet.microsoft.com/download
chcp 65001 >nul
cd /d "%~dp0"
where dotnet >nul 2>nul || (echo .NET introuvable : installez le SDK depuis https://dotnet.microsoft.com/download & pause & exit /b 1)
dotnet run
pause
