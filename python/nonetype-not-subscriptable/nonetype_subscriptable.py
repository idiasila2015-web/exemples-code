# -*- coding: utf-8 -*-
"""
Python : corriger « TypeError: 'NoneType' object is not subscriptable ».

Exemple Mondo Tutos (code libre, licence MIT). Aucune bibliothèque à installer. Données fictives.

Le message veut dire : « tu as mis des crochets [ ] après une valeur qui vaut None ».
None n'est ni une liste, ni un dictionnaire, ni une chaîne : on ne peut pas écrire None[0] ou None["nom"].
La vraie question est donc : POURQUOI cette variable vaut-elle None ?

Les 6 causes vues ici :
  1. l'erreur elle-même, et comment lire la ligne fautive (les ^ de Python 3.11+) ;
  2. une fonction qui oublie le « return » (elle renvoie alors None) ;
  3. liste = liste.sort() : sort() trie sur place et renvoie None ;
  4. dict.get() renvoie None quand la clé n'existe pas ;
  5. re.match() / re.search() renvoient None quand le motif n'est pas trouvé ;
  6. une recherche qui ne trouve rien et renvoie None (fichier, base, API, find() de BeautifulSoup...).
Puis 7 : les « cousines » de cette erreur, même cause, même correction.
"""
import re
import sys
import traceback

PY311 = sys.version_info >= (3, 11)


def titre(texte):
    print()
    print(f"--- {texte}")


def erreur_courte(exc):
    """Affiche le type et le message de l'exception, comme la dernière ligne d'une trace Python."""
    print(f"{type(exc).__name__}: {exc}")


# ----------------------------------------------------------------------------------------------
titre("1. L'erreur : des crochets après None")
panier = None                      # par exemple le résultat d'une fonction qui n'a rien trouvé
try:
    premier = panier[0]
except TypeError as exc:
    erreur_courte(exc)
    # La trace complète montre la ligne ; depuis Python 3.11 elle souligne aussi l'expression avec des ^.
    lignes = traceback.format_exception(exc)[-3:]
    for ligne in "".join(lignes).splitlines():
        if ligne.strip().startswith(("premier", "~", "^")):
            print("   " + ligne.strip())
print("-> « subscriptable » = qu'on peut indexer avec [ ]. None ne l'est pas.")
print("-> Le problème n'est PAS les crochets : c'est que la variable vaut None. Cherchez d'où elle vient.")

# ----------------------------------------------------------------------------------------------
titre("2. Une fonction qui oublie le return")
CLIENTS = {"C01": {"nom": "Amine Exemple", "ville": "Lyon"},
           "C02": {"nom": "Sara Fictive", "ville": "Tunis"}}


def trouver_client_oubli(code):
    client = CLIENTS.get(code)
    print(f"   client trouvé : {client['nom']}")
    # ... et pas de return : Python renvoie None automatiquement


try:
    c = trouver_client_oubli("C01")
    print("   ville :", c["ville"])
except TypeError as exc:
    print("   ", end="")
    erreur_courte(exc)


def trouver_client(code):
    return CLIENTS.get(code)          # correction : on RENVOIE le résultat


c = trouver_client("C01")
print("Corrigé : ville =", c["ville"])

# ----------------------------------------------------------------------------------------------
titre("3. liste = liste.sort() : sort() renvoie None")
notes = [12, 8, 15, 10]
try:
    notes = notes.sort()           # ERREUR : notes vaut maintenant None
    print(notes[0])
except TypeError as exc:
    erreur_courte(exc)

notes = [12, 8, 15, 10]
notes.sort()                       # correction 1 : sort() modifie la liste, sans « = »
print("Corrigé (sort sans =)  :", notes, "-> plus petite note :", notes[0])
notes = [12, 8, 15, 10]
triees = sorted(notes)             # correction 2 : sorted() renvoie une NOUVELLE liste
print("Corrigé (sorted)       :", triees, "-> plus petite note :", triees[0])
print("-> Même piège avec append(), reverse(), insert(), update(), random.shuffle() : ils renvoient None.")

# ----------------------------------------------------------------------------------------------
titre("4. dict.get() renvoie None si la clé n'existe pas")
config = {"application": {"nom": "Démo", "version": "1.0"}}
try:
    hote = config.get("base")["hote"]       # la clé « base » n'existe pas -> None["hote"]
except TypeError as exc:
    erreur_courte(exc)

hote = config.get("base", {}).get("hote", "localhost")   # correction : valeur par défaut
print("Corrigé (valeur par défaut) : hote =", hote)
base = config.get("base")
if base is None:                                            # ou : on teste et on prévient clairement
    print("Corrigé (test is None)      : la section « base » manque dans la configuration")

# ----------------------------------------------------------------------------------------------
titre("5. re.match() renvoie None si le motif n'est pas trouvé")
texte = "Code postal : 69001"
try:
    m = re.match(r"\d{5}", texte)       # match() cherche AU DÉBUT du texte : il ne trouve rien
    print(m[0])
except TypeError as exc:
    erreur_courte(exc)

m = re.search(r"\d{5}", texte)          # correction : search() cherche partout...
if m is not None:                       # ... et on teste toujours le résultat
    print("Corrigé (search + test) : code postal =", m[0])

# ----------------------------------------------------------------------------------------------
titre("6. Une recherche qui ne trouve rien")
PRODUITS = [{"ref": "P10", "nom": "Clavier", "prix": 25.0},
            {"ref": "P20", "nom": "Souris", "prix": 12.5}]


def chercher_produit(ref):
    for p in PRODUITS:
        if p["ref"] == ref:
            return p
    return None                         # rien trouvé (c'est aussi ce que fait find() de BeautifulSoup)


for ref in ["P20", "P99"]:
    try:
        print(f"   {ref} : prix = {chercher_produit(ref)['prix']}")
    except TypeError as exc:
        print(f"   {ref} : ", end="")
        erreur_courte(exc)

for ref in ["P20", "P99"]:              # correction : tester avant d'utiliser
    produit = chercher_produit(ref)
    if produit is None:
        print(f"Corrigé : {ref} introuvable, on continue sans planter")
    else:
        print(f"Corrigé : {ref} -> {produit['nom']} à {produit['prix']} €")

# ----------------------------------------------------------------------------------------------
titre("7. Les cousines : même cause (une valeur None), même correction")
rien = None
essais = [("rien[0]", lambda: rien[0]),
          ("rien.upper()", lambda: rien.upper()),
          ("for x in rien", lambda: [x for x in rien]),
          ("len(rien)", lambda: len(rien))]
for code, essai in essais:
    try:
        essai()
    except (TypeError, AttributeError) as exc:
        print(f"   {code:<15} -> {type(exc).__name__}: {exc}")
print("-> Toujours : afficher la variable (print(repr(x))) juste avant la ligne, remonter à l'endroit")
print("   où elle reçoit None, puis corriger (return oublié, valeur par défaut, test « is None »).")
