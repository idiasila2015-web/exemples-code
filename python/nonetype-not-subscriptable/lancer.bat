@echo off
rem Lance l'exemple sous Windows. Prerequis : Python 3.10 ou plus recent (https://www.python.org/downloads/).
cd /d "%~dp0"
chcp 65001 >nul
set PYTHONIOENCODING=utf-8
py -3 nonetype_subscriptable.py 2>nul || python nonetype_subscriptable.py
if not "%1"=="auto" pause
