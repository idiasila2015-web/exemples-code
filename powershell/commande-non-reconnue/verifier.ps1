# « Le terme … n'est pas reconnu comme nom d'applet de commande, fonction, fichier de script ou programme exécutable »
# Les 6 causes les plus fréquentes, reproduites puis corrigées. Exemple testé (Windows PowerShell 5.1).
# Mondo Facto / Mondo Tutos - licence MIT. Ne modifie rien sur votre PC : tout est créé dans bac_a_sable\,
# et le PATH n'est changé que pour cette fenêtre PowerShell (il redevient normal à sa fermeture).

$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$bac = Join-Path $PSScriptRoot 'bac_a_sable'
if (Test-Path -LiteralPath $bac) { Remove-Item -LiteralPath $bac -Recurse -Force }
New-Item -Path $bac -ItemType Directory | Out-Null
$utf8bom = [Text.UTF8Encoding]::new($true)   # PowerShell 5.1 lit mal les accents d'un .ps1 sans BOM
function Ecrire([string]$chemin, [string]$texte) {
    $plein = Join-Path $bac $chemin
    New-Item -Path (Split-Path $plein) -ItemType Directory -Force | Out-Null
    [IO.File]::WriteAllText($plein, $texte, $utf8bom)
}

# Fichiers de test (données fictives)
Ecrire 'bonjour.ps1'                "Write-Output '    bonjour.ps1 a bien été exécuté'"
Ecrire 'Mon dossier\rapport.ps1'    "Write-Output '    rapport.ps1 a bien été exécuté'"
Ecrire 'outils.ps1'                 "function Dire-Bonjour { Write-Output '    Dire-Bonjour fonctionne' }"
Ecrire 'ordre.ps1'                  "Dire-Merci`r`nfunction Dire-Merci { Write-Output '    merci' }"
Ecrire 'MonModule\MonModule.psm1'   "function Get-Salutation { Write-Output '    Get-Salutation vient du module MonModule' }"
Ecrire 'programmes\outil.cmd'       "@echo     outil.cmd : OK (trouve grace au PATH)"

# Lance un bloc de code ; si une commande est introuvable, affiche laquelle au lieu de planter
function Essayer([scriptblock]$bloc) {
    try { & $bloc }
    catch [System.Management.Automation.CommandNotFoundException] {
        Write-Output "    ERREUR : « $($_.TargetObject) » n'est pas reconnu  ($($_.FullyQualifiedErrorId))"
    }
}

Push-Location -LiteralPath $bac
try {
# ---------------------------------------------------------------------------------------------
Write-Output '--- 1. Le message complet (ici une faute de frappe : Get-ChildItme au lieu de Get-ChildItem)'
try { Get-ChildItme } catch { Write-Output ('    ' + $_.Exception.Message) }
Write-Output '  Correction : retrouver le vrai nom avec un joker (ou la touche Tab pour compléter)'
Get-Command -Name '*ChildItem*' -CommandType Cmdlet | ForEach-Object { Write-Output "    $($_.Name)" }
Write-Output ''

# ---------------------------------------------------------------------------------------------
Write-Output '--- 2. Script du dossier courant lancé sans .\'
Essayer { bonjour.ps1 }
Write-Output '  Correction : PowerShell ne cherche jamais dans le dossier courant, il faut écrire .\'
Essayer { .\bonjour.ps1 }
Write-Output ''

# ---------------------------------------------------------------------------------------------
Write-Output '--- 3. Chemin avec des espaces, sans guillemets'
Essayer { .\Mon dossier\rapport.ps1 }
Write-Output "  Correction : guillemets + opérateur d'appel &  (sans &, PowerShell afficherait juste le texte)"
Essayer { & '.\Mon dossier\rapport.ps1' }
Write-Output ''

# ---------------------------------------------------------------------------------------------
Write-Output "--- 4. Fonction d'un autre script : lancé normalement, il oublie ses fonctions en se terminant"
Essayer { .\outils.ps1; Dire-Bonjour }
Write-Output '  Correction : le « dot-sourcing » (un point, un espace, puis le script) garde ses fonctions'
. .\outils.ps1
Essayer { Dire-Bonjour }
Write-Output "  Et une fonction appelée AVANT sa définition dans le même script n'existe pas encore :"
Essayer { .\ordre.ps1 }
Write-Output ''

# ---------------------------------------------------------------------------------------------
Write-Output "--- 5. Commande d'un module qui n'est pas chargé (dossier hors de `$env:PSModulePath)"
Essayer { Get-Salutation }
Write-Output '  Correction : Import-Module (ou installer le module dans un dossier de $env:PSModulePath)'
Import-Module -Name (Join-Path $bac 'MonModule')
Essayer { Get-Salutation }
Write-Output ''

# ---------------------------------------------------------------------------------------------
Write-Output "--- 6. Programme installé mais absent du PATH (node, git, python… après une installation)"
$dossierOutil = Join-Path $bac 'programmes'
Write-Output "  Get-Command outil -ErrorAction SilentlyContinue -> $([bool](Get-Command outil -ErrorAction SilentlyContinue))"
Essayer { outil }
Write-Output '  Correction pour cette fenêtre : ajouter le dossier au PATH de la session'
$env:Path = $env:Path + ';' + $dossierOutil
Write-Output "  Get-Command outil -ErrorAction SilentlyContinue -> $([bool](Get-Command outil -ErrorAction SilentlyContinue))"
Essayer { outil }
Write-Output '  Après une installation : fermer et rouvrir PowerShell, ou recharger le PATH enregistré :'
Write-Output "    `$env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')"
}
finally {
    Pop-Location
    Remove-Module -Name MonModule -ErrorAction SilentlyContinue
}
Write-Output ''
Write-Output 'Terminé. Rien n''a été modifié sur le PC (bac_a_sable\ peut être supprimé).'
