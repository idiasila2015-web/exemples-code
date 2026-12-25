@echo off
rem Lance l exemple dans tempdb (base temporaire de SQL Server) : rien n est touche dans vos bases.
rem SQL Server Express : remplacez localhost par localhost\SQLEXPRESS
chcp 65001 >nul
cd /d "%~dp0"
sqlcmd -S localhost -E -d tempdb -f 65001 -W -i cle_en_double.sql
pause
