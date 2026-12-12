# « L'exécution de scripts est désactivée sur ce système » : comprendre et corriger, sans baisser la sécurité.
# Exemple complet et testé (Windows PowerShell 5.1). Mondo Facto / Mondo Tutos - licence MIT.
# Ce script NE MODIFIE PAS la stratégie de votre PC : chaque essai tourne dans un PowerShell enfant
# (portée « Process », qui disparaît quand il se ferme). Les fichiers sont créés dans bac_a_sable\.

$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$bac = Join-Path $PSScriptRoot 'bac_a_sable'
if (Test-Path -LiteralPath $bac) { Remove-Item -LiteralPath $bac -Recurse -Force }
New-Item -Path $bac -ItemType Directory | Out-Null

# Un petit script de test, écrit en UTF-8 avec BOM (sinon les accents sont abîmés sous PowerShell 5.1)
$test = Join-Path $bac 'bonjour.ps1'
[IO.File]::WriteAllText($test, "Write-Output 'Bonjour : le script a bien été exécuté.'", [Text.UTF8Encoding]::new($true))

# Lance le script de test dans un PowerShell enfant avec une stratégie donnée (portée Process seulement)
function Essayer([string]$strategie) {
    $cmd = "try { & '$test' } catch { 'BLOQUÉ : ' + `$_.FullyQualifiedErrorId + ' (' + `$_.Exception.GetType().Name + ')' }"
    $r = powershell.exe -NoProfile -ExecutionPolicy $strategie -Command $cmd
    Write-Output "  -ExecutionPolicy $($strategie.PadRight(12)) -> $r"
}

# ---------------------------------------------------------------------------------------------
Write-Output '--- 1. Les 5 portées, de la plus forte à la plus faible (valeurs de VOTRE PC)'
# MachinePolicy et UserPolicy viennent d'une stratégie de groupe (PC d'entreprise) : elles gagnent toujours.
Get-ExecutionPolicy -List | ForEach-Object { Write-Output ("  {0,-14} {1}" -f $_.Scope, $_.ExecutionPolicy) }
Write-Output "  Stratégie effective ici : $(Get-ExecutionPolicy)   (lancer.bat a mis Bypass pour cette fenêtre)"
Write-Output ''

# ---------------------------------------------------------------------------------------------
Write-Output '--- 2. Restricted (défaut de Windows 10/11 grand public) : AUCUN script .ps1'
Essayer 'Restricted'
Write-Output "  -> c'est l'erreur « l'exécution de scripts est désactivée sur ce système »"
Write-Output ''

# ---------------------------------------------------------------------------------------------
Write-Output '--- 3. RemoteSigned : vos scripts locaux passent'
Essayer 'RemoteSigned'
Write-Output ''

# ---------------------------------------------------------------------------------------------
Write-Output "--- 4. Un script « téléchargé » (marque Internet) reste bloqué en RemoteSigned"
# Windows ajoute un flux caché Zone.Identifier aux fichiers venus d'Internet (navigateur, pièce jointe, ZIP).
# On l'imite ici avec ZoneId=3 (zone Internet).
Set-Content -LiteralPath $test -Stream 'Zone.Identifier' -Value "[ZoneTransfer]`r`nZoneId=3"
Write-Output "  Marque lue : $((Get-Content -LiteralPath $test -Stream 'Zone.Identifier') -join ' ')"
Essayer 'RemoteSigned'
Write-Output ''

# ---------------------------------------------------------------------------------------------
Write-Output "--- 5. Unblock-File retire la marque (seulement si vous faites confiance au script !)"
Unblock-File -LiteralPath $test
$reste = @(Get-Item -LiteralPath $test -Stream * | Where-Object Stream -eq 'Zone.Identifier').Count
Write-Output "  Flux Zone.Identifier restants : $reste"
Essayer 'RemoteSigned'
Write-Output ''

# ---------------------------------------------------------------------------------------------
Write-Output '--- 6. Bypass : tout passe, pour CE lancement seulement'
Essayer 'Bypass'
Write-Output ''

# ---------------------------------------------------------------------------------------------
Write-Output '--- 7. La correction durable, à taper VOUS-MÊME (ce script ne la fait pas)'
Write-Output '  Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser'
Write-Output '  -> pour votre compte seulement, sans droits administrateur ; à éviter : Unrestricted / Bypass en LocalMachine'
