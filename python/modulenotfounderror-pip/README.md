# Python : corriger « ModuleNotFoundError: No module named … » et « 'pip' n'est pas reconnu »

Exemple complet et testé (Python 3.14, marche dès Python 3.8), sans aucune bibliothèque : pourquoi Python ne trouve pas
un module « pourtant installé », et comment installer au bon endroit.

| Fichier | Rôle |
|---|---|
| `module_introuvable.py` | le programme commenté (7 cas) ; crée ses petits modules de test dans `resultats/` |
| `lancer.bat` / `lancer.sh` | lance l'exemple (Windows / Linux-macOS) |
| `sortie_attendue.txt` | ce que vous devez obtenir (la version de Python peut différer) |

## Lancer

- **Windows** : double-cliquez sur `lancer.bat` (Python 3.8 ou plus récent doit être installé).
- **Linux / macOS** : `sh lancer.sh`

## Ce que montre l'exemple

1. L'erreur exacte : `ModuleNotFoundError: No module named '…'`.
2. Quel Python lance le script (`sys.executable`, venv actif ou non) : pip installe dans le Python qui le lance.
3. Un module « maison » rangé dans un autre dossier : `sys.path`.
4. Le nom à installer n'est pas le nom à importer : `pillow` → `import PIL`, `opencv-python` → `import cv2`…
5. Le piège du fichier qui porte le nom d'un module (`csv.py`).
6. « 'pip' n'est pas reconnu » : `py -m pip install …` (Windows) ou `python -m pip install …`.
7. Une fonction qui vérifie une liste de modules et affiche la commande d'installation.

**Vidéo :** https://youtu.be/6jdHadavbBI

Données fictives. Code libre (licence MIT). Blog : https://mondo-facto.blogspot.com

**Tutoriel écrit pas à pas (explications, pièges, FAQ) :** https://mondo-facto.blogspot.com/2026/12/python-corriger-modulenotfounderror-no.html
