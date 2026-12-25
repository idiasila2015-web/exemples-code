#!/bin/sh
# SQL Server sous Linux/macOS (Docker) : adaptez -S, -U et le mot de passe (demandé à l'écran).
cd "$(dirname "$0")"
sqlcmd -S localhost -U sa -d tempdb -f 65001 -W -i cle_en_double.sql
