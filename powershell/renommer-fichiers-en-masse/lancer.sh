#!/bin/sh
# PowerShell 7 (pwsh) sous Linux/macOS : https://learn.microsoft.com/powershell/scripting/install/installing-powershell
cd "$(dirname "$0")" && pwsh -NoProfile -File renommer.ps1
