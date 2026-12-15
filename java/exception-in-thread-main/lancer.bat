@echo off
rem Lance l'exemple. Prerequis : Java (JDK) 11 ou plus recent (messages detailles des NullPointerException : Java 14+).
cd /d "%~dp0"
chcp 65001 >nul
rem -g garde le nom des variables : le message dit alors because "article" is null
javac -g -encoding UTF-8 -d classes TraceErreurs.java || (pause & exit /b 1)
java -Dstdout.encoding=UTF-8 -Dfile.encoding=UTF-8 -cp classes TraceErreurs %1
if not "%1"=="auto" pause
