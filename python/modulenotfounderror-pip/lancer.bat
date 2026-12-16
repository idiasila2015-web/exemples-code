@echo off
rem Lance l'exemple sous Windows. Prerequis : Python 3.8 ou plus recent (https://www.python.org/downloads/).
cd /d "%~dp0"
chcp 65001 >nul
set PYTHONIOENCODING=utf-8
py -3 module_introuvable.py 2>nul || python module_introuvable.py
if not "%1"=="auto" pause
