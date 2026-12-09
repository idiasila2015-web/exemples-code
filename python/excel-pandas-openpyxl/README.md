# Python : lire et écrire un fichier Excel (pandas + openpyxl)

Exemple complet et testé (Python 3.12, pandas 3.1, openpyxl 3.1.5) : on lit un classeur de ventes,
on calcule des totaux, on écrit un nouveau classeur à 3 feuilles, puis on le met en forme et on y ajoute une formule Excel.

| Fichier | Rôle |
|---|---|
| `donnees/ventes.xlsx` | le classeur d'exemple (12 ventes **fictives** d'une papeterie) |
| `lire_ecrire_excel.py` | le programme commenté |
| `creer_exemple.py` | recrée `donnees/ventes.xlsx` si vous l'avez modifié |
| `requirements.txt` | `pandas` et `openpyxl` |
| `lancer.bat` / `lancer.sh` | crée un environnement `.venv`, installe les bibliothèques et lance l'exemple |
| `sortie_attendue.txt` | ce que vous devez obtenir |

## Lancer

**Windows :** double-cliquez sur `lancer.bat` (Python depuis https://www.python.org/downloads/).

**À la main :**
```
python -m venv .venv
.venv\Scripts\python -m pip install -r requirements.txt     (Linux/macOS : .venv/bin/python ...)
.venv\Scripts\python lire_ecrire_excel.py
```

Résultat : `resultats/synthese.xlsx` avec les feuilles **Détail**, **Par produit** (+ ligne TOTAL en formule `=SUM`)
et **Par catégorie**.

## Ce que montre l'exemple

1. `pd.read_excel(fichier, sheet_name="Ventes")` : la 1re ligne devient le nom des colonnes.
2. Colonne calculée `Montant = Quantité × Prix unitaire`, puis `groupby(...).sum()`.
3. `pd.ExcelWriter(..., engine="openpyxl")` + `to_excel(..., sheet_name=..., index=False)` : plusieurs feuilles dans un seul fichier.
4. `openpyxl.load_workbook` : en-têtes en gras sur fond bleu, largeur des colonnes, format `€`, volets figés,
   et une vraie formule `=SUM(C2:C7)` que Excel recalcule.

Pièges courants : `ImportError: Missing optional dependency 'openpyxl'` (pandas a besoin d'openpyxl pour les .xlsx), fichier ouvert dans Excel
pendant l'écriture (`PermissionError`), et `index=False` oublié (colonne 0, 1, 2… en trop).

**Vidéo :** https://youtu.be/GiZULF5Dvhs

Données fictives. Code libre (licence MIT). **Tutoriel écrit pas à pas (explications, pièges, FAQ) :** https://mondo-facto.blogspot.com/2026/12/python-lire-et-ecrire-un-fichier-excel.html
