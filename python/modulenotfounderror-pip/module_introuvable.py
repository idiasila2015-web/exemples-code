# -*- coding: utf-8 -*-
"""
Python : corriger « ModuleNotFoundError: No module named ... » et « 'pip' n'est pas reconnu ».

Exemple Mondo Tutos (code libre, licence MIT). Aucune bibliothèque à installer : l'exemple crée
ses propres petits modules de test dans le dossier resultats/ (données fictives).

Les 6 causes vues ici :
  1. le module n'est installé dans AUCUN Python ;
  2. il est installé, mais dans un AUTRE Python que celui qui lance le script ;
  3. le module est un fichier .py qui n'est pas dans le bon dossier ;
  4. le nom à installer n'est pas le nom à importer (pillow -> PIL) ;
  5. un de vos fichiers porte le nom d'un module (csv.py, random.py...) ;
  6. « pip n'est pas reconnu » : lancer pip PAR Python (py -m pip).
"""
import importlib.util
import os
import subprocess
import sys
from pathlib import Path

ICI = Path(__file__).resolve().parent
RESULTATS = ICI / "resultats"


def titre(texte):
    print()
    print(f"--- {texte}")


# ----------------------------------------------------------------------------------------------
titre("1. L'erreur : importer un module qui n'est pas installé")
try:
    import module_exemple_absent  # noqa: F401  (ce module n'existe nulle part : c'est voulu)
except ModuleNotFoundError as erreur:
    print(f"{type(erreur).__name__}: {erreur}")
    print("-> Python a cherché le module dans tous ses dossiers (sys.path) et ne l'a pas trouvé.")

# ----------------------------------------------------------------------------------------------
titre("2. Quel Python lance ce script ? (la cause n° 1 du « pourtant je l'ai installé »)")
# sys.executable = le chemin complet du python.exe qui exécute CE script.
# pip installe dans le Python qui le lance : si ce n'est pas le même, le module reste introuvable.
print("Programme :", Path(sys.executable).name)
print("Version   :", f"{sys.version_info.major}.{sys.version_info.minor}")
dans_venv = sys.prefix != sys.base_prefix
print("Environnement virtuel (venv) actif :", "oui" if dans_venv else "non")
print("La bonne commande pour installer DANS ce Python :")
print("   Windows : py -m pip install nom_du_paquet")
print("   partout : <chemin de sys.executable> -m pip install nom_du_paquet")

# ----------------------------------------------------------------------------------------------
titre("3. Un module « maison » rangé dans un autre dossier")
outils = RESULTATS / "mes_outils"
outils.mkdir(parents=True, exist_ok=True)
(outils / "calculs.py").write_text(
    "def ttc(ht, taux=0.20):\n    return round(ht * (1 + taux), 2)\n", encoding="utf-8")

try:
    import calculs  # noqa: F401
except ModuleNotFoundError as erreur:
    print("Avant :", f"{type(erreur).__name__}: {erreur}")

# Python cherche d'abord dans le dossier du script lancé, puis dans sys.path.
# Solution propre : mettre calculs.py à côté du script, ou ajouter son dossier à sys.path.
sys.path.insert(0, str(outils))
import calculs  # noqa: E402

print("Après ajout du dossier à sys.path : calculs.ttc(100) =", calculs.ttc(100))
sys.path.remove(str(outils))

# ----------------------------------------------------------------------------------------------
titre("4. Le nom à installer n'est pas toujours le nom à importer")
NOMS = [  # (commande pip, ligne import)
    ("pip install pillow", "import PIL"),
    ("pip install opencv-python", "import cv2"),
    ("pip install beautifulsoup4", "import bs4"),
    ("pip install scikit-learn", "import sklearn"),
    ("pip install pyyaml", "import yaml"),
    ("pip install python-dateutil", "import dateutil"),
]
for installer, importer in NOMS:
    print(f"   {installer:<30} ->  {importer}")
print("-> « pip install PIL » ou « pip install cv2 » ne donnent pas le bon paquet.")

# ----------------------------------------------------------------------------------------------
titre("5. Piège : un fichier à vous qui porte le nom d'un module")
ombre = RESULTATS / "mon_projet"
ombre.mkdir(parents=True, exist_ok=True)
(ombre / "csv.py").write_text("# fichier vide créé par erreur, nommé comme le module csv\n", encoding="utf-8")
(ombre / "lire.py").write_text("import csv\nprint(csv.reader)\n", encoding="utf-8")

# On lance lire.py dans un nouveau Python : son dossier passe en premier dans sys.path,
# donc « import csv » charge NOTRE csv.py vide au lieu du vrai module csv.
r = subprocess.run([sys.executable, "lire.py"], cwd=ombre, capture_output=True, text=True,
                   encoding="utf-8", errors="replace")
derniere = r.stderr.strip().splitlines()[-1]
print("Erreur obtenue :", derniere.split(" (consider")[0])
(ombre / "csv.py").rename(ombre / "mon_csv.py")
r = subprocess.run([sys.executable, "lire.py"], cwd=ombre, capture_output=True, text=True,
                   encoding="utf-8", errors="replace")
print("Après avoir renommé csv.py en mon_csv.py :", "OK" if r.returncode == 0 else "échec")
(ombre / "mon_csv.py").unlink()

# ----------------------------------------------------------------------------------------------
titre("6. « 'pip' n'est pas reconnu en tant que commande interne » : passer par Python")
# La commande « pip » seule n'existe que si le dossier Scripts de Python est dans le PATH.
# « python -m pip » (ou « py -m pip » sous Windows) marche toujours, sans toucher au PATH.
r = subprocess.run([sys.executable, "-m", "pip", "--version"], capture_output=True, text=True)
print("pip disponible pour ce Python (python -m pip) :", "oui" if r.returncode == 0 else "non")
if r.returncode != 0:
    print("-> Le réinstaller : py -m ensurepip --upgrade")
print("Commande « pip » seule trouvée dans le PATH   : voir « where pip » (Windows) ou « which pip »")

# ----------------------------------------------------------------------------------------------
titre("7. Vérifier une liste de modules avant de lancer un programme")


def verifier_modules(noms):
    """Renvoie la liste des modules introuvables et affiche la commande pour les installer."""
    manquants = []
    for nom in noms:
        present = importlib.util.find_spec(nom) is not None
        print(f"   {nom:<22} {'présent' if present else 'ABSENT'}")
        if not present:
            manquants.append(nom)
    if manquants:
        print("   À installer :", "py -m pip install " + " ".join(manquants))
    return manquants


verifier_modules(["json", "csv", "sqlite3", "module_exemple_absent"])
print()
print("Terminé. (Ce script ne modifie rien en dehors de son dossier resultats/.)")
