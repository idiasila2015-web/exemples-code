@echo off
rem Lance l'exemple sous Windows. Prerequis : Python 3.10 ou plus recent (https://www.python.org/downloads/).
cd /d "%~dp0"
chcp 65001 >nul
set PYTHONIOENCODING=utf-8
py -3 valueerror_int.py 2>nul || python valueerror_int.py
if not "%1"=="auto" pause
