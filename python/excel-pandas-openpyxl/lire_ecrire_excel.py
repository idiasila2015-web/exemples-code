"""Lire et écrire un fichier Excel en Python avec pandas et openpyxl.

1. pandas lit donnees/ventes.xlsx dans un tableau (DataFrame)
2. on ajoute une colonne calculée et on fait des totaux par produit et par catégorie
3. pandas écrit un nouveau classeur à 3 feuilles : resultats/synthese.xlsx
4. openpyxl met en forme ce classeur (en-têtes en gras, largeurs, format euro) et ajoute une formule Excel

Prérequis : pip install pandas openpyxl
Lancement : python lire_ecrire_excel.py
Données fictives.
"""
from pathlib import Path

import pandas as pd
from openpyxl import load_workbook
from openpyxl.styles import Font, PatternFill

DOSSIER = Path(__file__).parent
SOURCE = DOSSIER / "donnees" / "ventes.xlsx"
RESULTAT = DOSSIER / "resultats" / "synthese.xlsx"


def lire_ventes():
    # 1. Lire la feuille « Ventes » : la 1re ligne devient le nom des colonnes
    ventes = pd.read_excel(SOURCE, sheet_name="Ventes")
    print(f"{len(ventes)} lignes lues, colonnes : {list(ventes.columns)}")
    print(ventes.head(3).to_string(index=False))
    return ventes


def calculer(ventes):
    # 2. Colonne calculée, puis totaux par produit et par catégorie
    ventes["Montant"] = ventes["Quantité"] * ventes["Prix unitaire"]
    par_produit = (ventes.groupby("Produit", as_index=False)[["Quantité", "Montant"]]
                   .sum()
                   .sort_values("Montant", ascending=False))
    par_categorie = ventes.groupby("Catégorie", as_index=False)["Montant"].sum()
    return ventes, par_produit, par_categorie


def ecrire(ventes, par_produit, par_categorie):
    # 3. Un seul fichier, trois feuilles (pandas utilise openpyxl pour écrire le .xlsx)
    RESULTAT.parent.mkdir(exist_ok=True)
    with pd.ExcelWriter(RESULTAT, engine="openpyxl") as classeur:
        ventes.to_excel(classeur, sheet_name="Détail", index=False)
        par_produit.to_excel(classeur, sheet_name="Par produit", index=False)
        par_categorie.to_excel(classeur, sheet_name="Par catégorie", index=False)


def mettre_en_forme():
    # 4. openpyxl rouvre le fichier pour la présentation et ajoute une vraie formule Excel
    classeur = load_workbook(RESULTAT)
    for feuille in classeur.worksheets:
        for cellule in feuille[1]:                       # ligne d'en-tête
            cellule.font = Font(bold=True, color="FFFFFF")
            cellule.fill = PatternFill("solid", fgColor="0B1D42")
        for colonne in feuille.columns:                  # largeur selon le texte le plus long
            largeur = max(len(str(c.value)) for c in colonne if c.value is not None)
            feuille.column_dimensions[colonne[0].column_letter].width = largeur + 4
        for ligne in feuille.iter_rows(min_row=2):       # format monétaire sur les colonnes d'argent
            for cellule in ligne:
                if feuille.cell(1, cellule.column).value in ("Prix unitaire", "Montant"):
                    cellule.number_format = '#,##0.00 "€"'
        feuille.freeze_panes = "A2"                      # en-tête toujours visible

    detail = classeur["Détail"]
    for cellule in detail["A"][1:]:
        cellule.number_format = "DD/MM/YYYY"

    produits = classeur["Par produit"]
    fin = produits.max_row
    produits.cell(fin + 1, 1, "TOTAL").font = Font(bold=True)
    total = produits.cell(fin + 1, 3, f"=SUM(C2:C{fin})")  # formule recalculée par Excel
    total.font = Font(bold=True)
    total.number_format = '#,##0.00 "€"'
    classeur.save(RESULTAT)


def main():
    ventes = lire_ventes()
    ventes, par_produit, par_categorie = calculer(ventes)
    print("\nTotal par produit :")
    print(par_produit.to_string(index=False))
    print("\nTotal par catégorie :")
    print(par_categorie.to_string(index=False))
    print(f"\nChiffre d'affaires total : {ventes['Montant'].sum():.2f} €")
    ecrire(ventes, par_produit, par_categorie)
    mettre_en_forme()
    print(f"Fichier écrit : resultats/{RESULTAT.name} (feuilles : Détail, Par produit, Par catégorie)")


if __name__ == "__main__":
    main()
