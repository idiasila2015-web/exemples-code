@echo off
rem Lance l'exemple sous Windows. Prérequis : Python 3.10 ou plus récent (https://www.python.org/downloads/).
rem La 1re fois, crée un environnement .venv et installe pandas + openpyxl (connexion Internet nécessaire).
cd /d "%~dp0"
if not exist .venv\Scripts\python.exe (
  py -3 -m venv .venv 2>nul || python -m venv .venv || (echo Python introuvable : installez-le depuis python.org & pause & exit /b 1)
  .venv\Scripts\python.exe -m pip install -q -r requirements.txt || (pause & exit /b 1)
)
set PYTHONIOENCODING=utf-8
.venv\Scripts\python.exe lire_ecrire_excel.py
pause
