"""Crée le fichier d'exemple donnees/ventes.xlsx (données FICTIVES d'une petite papeterie).

Le fichier est déjà fourni dans le dossier ; ce script sert seulement à le recréer si vous l'avez modifié.
Lancement : python creer_exemple.py
"""
from datetime import date
from pathlib import Path

from openpyxl import Workbook

# Ventes inventées : (date, produit, catégorie, quantité, prix unitaire en euros)
VENTES = [
    (date(2026, 11, 2), "Cahier A4", "Papier", 12, 2.50),
    (date(2026, 11, 2), "Stylo bleu", "Écriture", 30, 0.80),
    (date(2026, 11, 5), "Classeur", "Rangement", 6, 4.20),
    (date(2026, 11, 9), "Cahier A4", "Papier", 20, 2.50),
    (date(2026, 11, 9), "Surligneur", "Écriture", 15, 1.30),
    (date(2026, 11, 12), "Ramette 500 f.", "Papier", 8, 5.90),
    (date(2026, 11, 16), "Stylo bleu", "Écriture", 25, 0.80),
    (date(2026, 11, 19), "Pochettes x100", "Rangement", 4, 6.50),
    (date(2026, 11, 23), "Classeur", "Rangement", 10, 4.20),
    (date(2026, 11, 26), "Ramette 500 f.", "Papier", 5, 5.90),
    (date(2026, 11, 28), "Surligneur", "Écriture", 9, 1.30),
    (date(2026, 11, 30), "Cahier A4", "Papier", 7, 2.50),
]


def main():
    classeur = Workbook()
    feuille = classeur.active
    feuille.title = "Ventes"
    feuille.append(["Date", "Produit", "Catégorie", "Quantité", "Prix unitaire"])
    for ligne in VENTES:
        feuille.append(list(ligne))
    for cellule in feuille["A"][1:]:
        cellule.number_format = "DD/MM/YYYY"
    destination = Path(__file__).parent / "donnees" / "ventes.xlsx"
    destination.parent.mkdir(exist_ok=True)
    classeur.save(destination)
    print(f"Fichier créé : {destination} ({len(VENTES)} ventes)")


if __name__ == "__main__":
    main()
