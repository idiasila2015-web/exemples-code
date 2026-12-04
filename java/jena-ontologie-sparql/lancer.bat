@echo off
rem Lance l'exemple SANS Maven. Prérequis : Java 21+ et Apache Jena 6 décompressé (https://jena.apache.org/download/).
rem Indiquez le dossier de Jena ci-dessous si la variable JENA_HOME n'existe pas.
if "%JENA_HOME%"=="" set JENA_HOME=C:\apache-jena-6.3.0
if not exist "%JENA_HOME%\lib" (echo Dossier Jena introuvable : %JENA_HOME% & pause & exit /b 1)
if not exist classes mkdir classes
javac -proc:none -encoding UTF-8 -cp "%JENA_HOME%\lib\*" -d classes src\main\java\exemple\PremierPasJena.java || (pause & exit /b 1)
java -Dstdout.encoding=UTF-8 -cp "classes;%JENA_HOME%\lib\*" exemple.PremierPasJena %*
pause
