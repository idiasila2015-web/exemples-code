@echo off
rem Lance l'exemple. Prerequis : Java (JDK) 11 ou plus recent. "lancer.bat clavier" : saisie au clavier.
cd /d "%~dp0"
chcp 65001 >nul
javac -encoding UTF-8 -d classes ScannerNextLine.java || (pause & exit /b 1)
java -Dstdout.encoding=UTF-8 -Dfile.encoding=UTF-8 -cp classes ScannerNextLine %1
if not "%1"=="auto" pause
