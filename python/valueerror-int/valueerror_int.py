# -*- coding: utf-8 -*-
"""
Python : corriger « ValueError: invalid literal for int() with base 10 ».

Exemple Mondo Tutos (code libre, licence MIT). Aucune bibliothèque à installer. Données fictives.

Le message veut dire : « le texte donné à int() n'est pas un nombre entier écrit en chiffres ».
Ce texte est affiché à la fin du message, entre apostrophes : c'est lui qu'il faut regarder en premier.

Les 6 causes vues ici :
  1. un nombre à virgule écrit avec un point : int("12.5") ;
  2. un texte vide : int("") ;
  3. la virgule française : float("12,5") échoue aussi ;
  4. des espaces de milliers ou un symbole : "1 250 €" ;
  5. l'en-tête d'un fichier CSV lu comme une donnée ;
  6. une saisie au clavier (input) qui n'est pas un nombre.
Puis 7 : pourquoi isdigit() n'est pas un bon test.
"""
import csv
import io
from decimal import Decimal


def titre(texte):
    print()
    print(f"--- {texte}")


def essai(fonction, texte):
    """Lance fonction(texte) et affiche le résultat ou l'erreur, comme la dernière ligne d'une trace Python."""
    try:
        print(f"   {fonction.__name__}({texte!r}) = {fonction(texte)}")
    except ValueError as exc:
        print(f"   ValueError: {exc}")


# ----------------------------------------------------------------------------------------------
titre("1. Un nombre à virgule donné à int()")
essai(int, "42")                    # correct
essai(int, "  42 ")                 # correct : les espaces autour sont ignorés
essai(int, "12.5")                  # ERREUR : ce n'est pas un entier

prix = float("12.5")                # correction : float() pour un nombre à virgule
print("Corrigé (float)      :", prix)
print("Corrigé (int(float)) :", int(float("12.5")), "-> int() coupe la partie décimale, sans arrondir")

# ----------------------------------------------------------------------------------------------
titre("2. Un texte vide")
essai(int, "")                      # ERREUR : champ non rempli, ligne vide d'un fichier

saisie = "   "
quantite = int(saisie) if saisie.strip() else 0     # correction : on décide quoi faire du vide
print("Corrigé (vide -> 0) :", quantite)

# ----------------------------------------------------------------------------------------------
titre("3. La virgule française")
essai(float, "12,5")                # ERREUR : Python attend un point, même sur un PC en français

print("Corrigé (replace) :", float("12,5".replace(",", ".")))
print("Corrigé (argent)  :", Decimal("12,50".replace(",", ".")), "-> Decimal garde les centimes exacts")

# ----------------------------------------------------------------------------------------------
titre("4. Espaces de milliers et symbole €")
essai(int, "1 250 €")               # ERREUR : l'espace et le symbole ne sont pas des chiffres
essai(int, "1\u00a0250")            # ERREUR : espace insécable (\xa0), invisible dans Excel ou sur le web


def nombre_fr(texte):
    """Convertit un nombre écrit à la française : '1 250,50 €' -> Decimal('1250.50')."""
    propre = "".join(texte.split())                     # enlève tous les espaces, insécables compris
    propre = propre.replace("€", "").replace(",", ".")
    return Decimal(propre)


for brut in ("1 250 €", "1\u00a0250", "1\u202f250,50 €", "-3,5"):
    print(f"Corrigé : {brut!r} -> {nombre_fr(brut)}")

# ----------------------------------------------------------------------------------------------
titre("5. L'en-tête d'un fichier CSV")
FICHIER = "article;quantite\nClavier;4\nSouris;10\n"    # contenu d'un petit fichier CSV
try:
    total = 0
    for ligne in csv.reader(io.StringIO(FICHIER), delimiter=";"):
        total += int(ligne[1])      # ERREUR : la 1re ligne contient le mot « quantite »
except ValueError as exc:
    print(f"   ValueError: {exc}")

total = 0
for ligne in csv.DictReader(io.StringIO(FICHIER), delimiter=";"):   # correction : l'en-tête est lu à part
    total += int(ligne["quantite"])
print("Corrigé (DictReader) : total =", total)

# ----------------------------------------------------------------------------------------------
titre("6. Une saisie au clavier")
REPONSES = iter(["vingt", "", "20"])        # réponses simulées, pour que l'exemple tourne tout seul


def demander(question):
    """Dans votre programme : return input(question)"""
    reponse = next(REPONSES)
    print(f"   {question}{reponse}")
    return reponse


while True:                                 # correction : on redemande jusqu'à obtenir un entier
    try:
        age = int(demander("Votre âge ? "))
        break
    except ValueError:
        print("   -> Entrez un nombre entier, par exemple 20.")
print("Corrigé : âge =", age)

# ----------------------------------------------------------------------------------------------
titre("7. Le piège de isdigit()")
for texte in ("20", "-5", "²"):
    try:
        resultat = str(int(texte))
    except ValueError:
        resultat = "ValueError"
    print(f"   {texte!r:5} isdigit() = {texte.isdigit()!s:5}  int() = {resultat}")
print("-> isdigit() refuse -5 et accepte ² : try / except ValueError est plus fiable.")
