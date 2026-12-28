@echo off
rem Lance l'exemple. Prerequis : un JDK 17 ou plus recent (javac et jar doivent etre presents, pas seulement java).
cd /d "%~dp0"
chcp 65001 >nul
javac -encoding UTF-8 -d classes ClassePrincipale.java || (pause & exit /b 1)
java -Dstdout.encoding=UTF-8 -Dfile.encoding=UTF-8 -cp classes ClassePrincipale
if not "%1"=="auto" pause
