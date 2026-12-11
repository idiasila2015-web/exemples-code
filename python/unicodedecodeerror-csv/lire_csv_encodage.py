"""Python : corriger « UnicodeDecodeError: 'utf-8' codec can't decode byte » en lisant un CSV.

Aucune bibliothèque à installer. Les fichiers de test (données fictives) sont créés dans resultats/.
"""
import csv
from pathlib import Path

DOSSIER = Path(__file__).resolve().parent / "resultats"
TEXTE = "nom;ville;prix\nCafé Zoé;Orléans;12 €\nCœur d'été;Nîmes;8 €\n"


def creer_fichiers():
    """Le même texte, enregistré de trois façons différentes."""
    DOSSIER.mkdir(exist_ok=True)
    for nom, encodage in [("windows", "cp1252"), ("utf8", "utf-8"), ("utf8_bom", "utf-8-sig")]:
        (DOSSIER / f"{nom}.csv").write_bytes(TEXTE.encode(encodage))


def erreur():
    """1. On reproduit l'erreur : un fichier Windows lu comme de l'UTF-8."""
    try:
        with open(DOSSIER / "windows.csv", encoding="utf-8") as f:
            print(f.read())
    except UnicodeDecodeError as e:
        print("UnicodeDecodeError :", e)


def octets():
    """2. La cause : la lettre é n'a pas les mêmes octets selon l'encodage."""
    for encodage in ["cp1252", "utf-8"]:
        print(f"é en {encodage:7} :", "é".encode(encodage).hex(" "))


def solution():
    """3. La solution : indiquer le bon encodage."""
    with open(DOSSIER / "windows.csv", encoding="cp1252", newline="") as f:
        for ligne in csv.DictReader(f, delimiter=";"):
            print(ligne["nom"], "|", ligne["ville"], "|", ligne["prix"])


def bom():
    """4. Colonne introuvable ? Un BOM invisible est collé au premier titre."""
    for encodage in ["utf-8", "utf-8-sig"]:
        with open(DOSSIER / "utf8_bom.csv", encoding=encodage, newline="") as f:
            titres = next(csv.reader(f, delimiter=";"))
        print(f"{encodage:9} :", ascii(titres[0]))


def fausses_solutions():
    """5. Ces réglages suppriment l'erreur... mais abîment le texte."""
    octets_windows = (DOSSIER / "windows.csv").read_bytes()
    octets_utf8 = (DOSSIER / "utf8.csv").read_bytes()
    print("errors='ignore'   :", octets_windows.decode("utf-8", errors="ignore").splitlines()[1])
    print("errors='replace'  :", ascii(octets_windows.decode("utf-8", errors="replace").splitlines()[1]))
    print("UTF-8 lu en cp1252 :", octets_utf8.decode("cp1252").splitlines()[1])


def lire_texte(chemin):
    """6. Essaie UTF-8 (avec ou sans BOM), puis l'encodage de Windows."""
    donnees = Path(chemin).read_bytes()
    for encodage in ("utf-8-sig", "cp1252"):
        try:
            return donnees.decode(encodage), encodage
        except UnicodeDecodeError:
            continue
    raise ValueError(f"Encodage inconnu : {chemin}")


def lecture_automatique():
    for nom in ["windows", "utf8", "utf8_bom"]:
        texte, encodage = lire_texte(DOSSIER / f"{nom}.csv")
        print(f"{nom + '.csv':13} -> {encodage:9} :", texte.splitlines()[1])


def ecrire_pour_excel():
    """7. Écrire un CSV qu'Excel ouvre avec les bons accents : utf-8-sig."""
    chemin = DOSSIER / "pour_excel.csv"
    with open(chemin, "w", encoding="utf-8-sig", newline="") as f:
        sortie = csv.writer(f, delimiter=";")
        sortie.writerow(["nom", "ville"])
        sortie.writerow(["Café Zoé", "Orléans"])
    print("Premiers octets :", chemin.read_bytes()[:3].hex(" "), "(le BOM)")


if __name__ == "__main__":
    creer_fichiers()
    for titre, fonction in [("1. L'erreur", erreur), ("2. La cause", octets), ("3. La solution", solution),
                            ("4. Le BOM invisible", bom), ("5. Les fausses solutions", fausses_solutions),
                            ("6. Lecture automatique", lecture_automatique), ("7. Écrire pour Excel", ecrire_pour_excel)]:
        print(f"--- {titre} ---")
        fonction()
        print()
