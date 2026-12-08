# Renommer des fichiers en masse avec PowerShell - exemple complet et testé (Windows PowerShell 5.1 et PowerShell 7).
# Mondo Facto / Mondo Tutos - licence MIT. Les fichiers sont FICTIFS et créés dans le dossier bac_a_sable\
# à chaque lancement : vos vrais fichiers ne sont jamais touchés.

$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$bac = Join-Path $PSScriptRoot 'bac_a_sable'

# ---------------------------------------------------------------------------------------------
# 0. Préparer un dossier de test : 7 fichiers fictifs avec des dates fixes (sortie identique à chaque fois)
# ---------------------------------------------------------------------------------------------
if (Test-Path -LiteralPath $bac) { Remove-Item -LiteralPath $bac -Recurse -Force }
New-Item -Path $bac -ItemType Directory | Out-Null
$modele = @(
    @('Vacances été 2026 (2).jpeg', '2026-07-15 10:30'),
    @('Vacances été 2026 (1).jpeg', '2026-07-14 09:00'),
    @('IMG 0042.jpg',               '2026-07-16 18:45'),
    @('facture mars.pdf',           '2026-03-31 12:00'),
    @('facture avril.pdf',          '2026-04-30 12:00'),
    @('notes réunion.txt',          '2026-05-12 08:15'),
    @('photo[1].jpeg',              '2026-07-17 11:00')
)
foreach ($m in $modele) {
    $f = New-Item -Path $bac -Name $m[0] -ItemType File -Value 'fichier fictif'
    $f.LastWriteTime = [datetime]::ParseExact($m[1], 'yyyy-MM-dd HH:mm', $null)
}

function Afficher($titre) {
    Write-Output "--- $titre"
    Get-ChildItem -LiteralPath $bac -File | Sort-Object Name | ForEach-Object { Write-Output "  $($_.Name)" }
    Write-Output ''
}

# Chaque renommage passe par cette fonction : -LiteralPath (les crochets [ ] ne sont pas des jokers)
# et un journal ancien -> nouveau, pour pouvoir tout annuler à la fin.
$journal = New-Object System.Collections.Generic.List[object]
function Renommer($fichier, [string]$nouveau) {
    if ($fichier.Name -ceq $nouveau) { return }               # même nom : Rename-Item refuserait
    Rename-Item -LiteralPath $fichier.FullName -NewName $nouveau
    $journal.Add([pscustomobject]@{ Ancien = $fichier.Name; Nouveau = $nouveau })
}

Afficher 'Au départ'

# ---------------------------------------------------------------------------------------------
# 1. Aperçu AVANT de renommer : on calcule les nouveaux noms sans rien toucher
# ---------------------------------------------------------------------------------------------
Write-Output '--- 1. Aperçu : espaces remplacés par _'
Get-ChildItem -LiteralPath $bac -File | Sort-Object Name |
    Where-Object { $_.Name -like '* *' } |
    ForEach-Object { Write-Output ('  {0}  ->  {1}' -f $_.Name, ($_.Name -replace ' ', '_')) }
Write-Output ''

# ---------------------------------------------------------------------------------------------
# 2. Appliquer. Les parenthèses autour de Get-ChildItem lisent TOUTE la liste avant de renommer :
#    sans elles, un fichier déjà renommé peut être relu et renommé une 2e fois.
# ---------------------------------------------------------------------------------------------
(Get-ChildItem -LiteralPath $bac -File) | Where-Object { $_.Name -like '* *' } |
    ForEach-Object { Renommer $_ ($_.Name -replace ' ', '_') }
Afficher '2. Après : espaces remplacés'

# ---------------------------------------------------------------------------------------------
# 3. Changer l'extension .jpeg -> .jpg. -replace utilise une expression régulière :
#    le point doit être échappé (\.) et $ veut dire « à la fin du nom ».
# ---------------------------------------------------------------------------------------------
(Get-ChildItem -LiteralPath $bac -File -Filter '*.jpeg') |
    ForEach-Object { Renommer $_ ($_.Name -replace '\.jpeg$', '.jpg') }
Afficher '3. Après : .jpeg devient .jpg'

# ---------------------------------------------------------------------------------------------
# 4. Ajouter la date de modification devant les factures (tri chronologique dans l'Explorateur)
# ---------------------------------------------------------------------------------------------
(Get-ChildItem -LiteralPath $bac -File -Filter 'facture*.pdf') |
    ForEach-Object { Renommer $_ ($_.LastWriteTime.ToString('yyyy-MM-dd') + '_' + $_.Name) }
Afficher '4. Après : date devant les factures'

# ---------------------------------------------------------------------------------------------
# 5. Numéroter les photos dans l'ordre où elles ont été prises : Vacances_001.jpg, _002...
#    Sort-Object lit toute la liste avant de renommer ; {0:D3} écrit le numéro sur 3 chiffres.
# ---------------------------------------------------------------------------------------------
$i = 0
Get-ChildItem -LiteralPath $bac -File -Filter '*.jpg' | Sort-Object LastWriteTime | ForEach-Object {
    $i++
    Renommer $_ ('Vacances_{0:D3}{1}' -f $i, $_.Extension)
}
Afficher '5. Après : photos numérotées par date'

# ---------------------------------------------------------------------------------------------
# 6. Garder une trace (CSV) puis TOUT ANNULER, en partant du dernier renommage
# ---------------------------------------------------------------------------------------------
$csv = Join-Path $PSScriptRoot 'journal_renommage.csv'
$journal | Export-Csv -LiteralPath $csv -NoTypeInformation -Delimiter ';' -Encoding UTF8
Write-Output "--- 6. $($journal.Count) renommages notés dans journal_renommage.csv, annulation..."
for ($k = $journal.Count - 1; $k -ge 0; $k--) {
    $l = $journal[$k]
    Rename-Item -LiteralPath (Join-Path $bac $l.Nouveau) -NewName $l.Ancien
}
Afficher 'Après annulation (noms d''origine)'
