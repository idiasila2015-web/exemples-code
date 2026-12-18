# Python : corriger « UnicodeDecodeError: 'utf-8' codec can't decode byte » (CSV, accents)

Exemple complet et testé (Python 3.12), sans aucune bibliothèque : pourquoi Python refuse de lire un fichier CSV venu
d'Excel ou de Windows, et comment le lire sans perdre les accents.

| Fichier | Rôle |
|---|---|
| `lire_csv_encodage.py` | le programme commenté (7 cas) ; crée ses fichiers de test dans `resultats/` |
| `lancer.bat` / `lancer.sh` | lance l'exemple (Windows / Linux-macOS) |
| `sortie_attendue.txt` | ce que vous devez obtenir |

## Lancer

- **Windows** : double-cliquez sur `lancer.bat` (Python 3.8 ou plus récent doit être installé).
- **Linux / macOS** : `sh lancer.sh`

## Ce que montre l'exemple

1. L'erreur : un fichier enregistré en `cp1252` (Windows) lu comme de l'UTF-8.
2. La cause : « é » vaut `e9` en cp1252 et `c3 a9` en UTF-8.
3. La solution : `open(fichier, encoding="cp1252")`.
4. Le BOM invisible (`﻿nom`) : lire avec `utf-8-sig`.
5. Les fausses solutions : `errors="ignore"` efface des lettres, un mauvais encodage donne « CafÃ© ».
6. Une fonction qui essaie UTF-8 puis cp1252.
7. Écrire un CSV qu'Excel ouvre avec les bons accents.

**Vidéo (1 min 31) :** https://youtu.be/PWp5vsFYYn8

Données fictives. Code libre (licence MIT). Blog : https://mondo-facto.blogspot.com

**Tutoriel écrit pas à pas (explications, pièges, FAQ) :** https://mondo-facto.blogspot.com/2026/12/python-corriger-unicodedecodeerror-utf.html
