# PowerShell : renommer des fichiers en masse (Rename-Item), avec aperçu et annulation

Exemple complet et testé (Windows PowerShell 5.1, compatible PowerShell 7) : remplacer les espaces, changer
une extension, ajouter la date devant un nom, numéroter des photos dans l'ordre où elles ont été prises…
puis **tout annuler** grâce à un journal CSV.

Le script crée lui-même 7 fichiers **fictifs** dans `bac_a_sable\` à chaque lancement : vos vrais fichiers
ne sont jamais touchés.

| Fichier | Rôle |
|---|---|
| `renommer.ps1` | le script commenté (UTF-8 avec BOM, pour les accents sous PowerShell 5.1) |
| `lancer.bat` / `lancer.sh` | lance l'exemple (Windows / PowerShell 7 sous Linux-macOS) |
| `sortie_attendue.txt` | ce que vous devez obtenir |

## Lancer

Double-cliquez sur `lancer.bat` (PowerShell est déjà installé sur Windows 10 et 11), ou dans une console :

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File renommer.ps1
```

## Ce que montre l'exemple

1. **Aperçu** des nouveaux noms avant de toucher à quoi que ce soit (sur vos fichiers, ajoutez aussi `-WhatIf`
   à `Rename-Item` : PowerShell affiche ce qu'il ferait sans le faire).
2. `Rename-Item -NewName` avec `-replace ' ', '_'` pour remplacer les espaces.
3. Changer l'extension avec une expression régulière : `-replace '\.jpeg$', '.jpg'` (point échappé, `$` = fin du nom).
4. Ajouter la date de modification devant un nom : `$_.LastWriteTime.ToString('yyyy-MM-dd')`.
5. Numéroter dans l'ordre chronologique : `Sort-Object LastWriteTime` puis `'Vacances_{0:D3}{1}' -f $i, $_.Extension`.
6. Noter chaque renommage dans `journal_renommage.csv` puis tout annuler en partant du dernier.

## Pièges

- **Fichier renommé deux fois** : `Get-ChildItem | Rename-Item` peut relire un fichier déjà renommé.
  Mettez `Get-ChildItem` entre parenthèses (ou passez par `Sort-Object`) pour lire toute la liste d'abord.
- **Crochets dans le nom** (`photo[1].jpeg`) : avec `-Path`, `[1]` est un joker et le fichier est « introuvable ».
  Utilisez toujours `-LiteralPath`.
- **Le point dans `-replace`** : sans `\`, `.` veut dire « n'importe quel caractère ».
- **Même nom** : `Rename-Item` refuse de renommer un fichier vers son propre nom ; on le saute.
- **« l'exécution de scripts est désactivée »** : lancez avec `-ExecutionPolicy Bypass` (pour cette fois seulement)
  plutôt que de baisser la sécurité de tout le PC.

Documentation officielle : https://learn.microsoft.com/powershell/module/microsoft.powershell.management/rename-item

Données fictives. Code libre (licence MIT). **Tutoriel écrit pas à pas (explications, pièges, FAQ) :** https://mondo-facto.blogspot.com/2026/12/powershell-renommer-des-fichiers-en.html

**Vidéo :** https://youtu.be/fIueVj3dob4
