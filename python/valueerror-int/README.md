# Python : corriger « ValueError: invalid literal for int() with base 10 »

Exemple complet et testé (Python 3.14 et 3.12), sans aucune bibliothèque : pourquoi `int()` refuse un texte,
et comment corriger chaque cause.

| Fichier | Rôle |
|---|---|
| `valueerror_int.py` | le programme commenté (7 cas) |
| `lancer.bat` / `lancer.sh` | lance l'exemple (Windows / Linux-macOS) |
| `sortie_attendue.txt` | ce que vous devez obtenir |

## Lancer

- **Windows** : double-cliquez sur `lancer.bat` (Python 3.10 ou plus récent doit être installé).
- **Linux / macOS** : `sh lancer.sh`

## Le message en une phrase

Le texte affiché à la fin du message, entre apostrophes, n'est pas un nombre entier écrit en chiffres.

## Ce que montre l'exemple

1. `int("12.5")` → `float("12.5")` (et `int(float(...))` coupe sans arrondir).
2. `int("")` : champ vide → tester `strip()` avant de convertir.
3. `float("12,5")` : virgule française → `replace(",", ".")`, `Decimal` pour l'argent.
4. `"1 250 €"` et l'espace insécable `\xa0` → une petite fonction de nettoyage `nombre_fr()`.
5. L'en-tête d'un CSV lu comme une donnée → `csv.DictReader`.
6. Une saisie au clavier → boucle `while True` + `try / except ValueError`.
7. Le piège : `isdigit()` refuse `-5` et accepte `²`.

**Vidéo :** https://youtu.be/17lFgy0jYoM

Données fictives. Code libre (licence MIT). Blog : https://mondo-facto.blogspot.com
