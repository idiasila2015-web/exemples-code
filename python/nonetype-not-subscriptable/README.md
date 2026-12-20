# Python : corriger « TypeError: 'NoneType' object is not subscriptable »

Exemple complet et testé (Python 3.14, marche dès Python 3.10), sans aucune bibliothèque : pourquoi une variable vaut
`None`, comment trouver la ligne fautive et comment corriger chaque cause.

| Fichier | Rôle |
|---|---|
| `nonetype_subscriptable.py` | le programme commenté (7 cas) |
| `lancer.bat` / `lancer.sh` | lance l'exemple (Windows / Linux-macOS) |
| `sortie_attendue.txt` | ce que vous devez obtenir (les `~~~^^^` n'apparaissent qu'à partir de Python 3.11) |

## Lancer

- **Windows** : double-cliquez sur `lancer.bat` (Python 3.10 ou plus récent doit être installé).
- **Linux / macOS** : `sh lancer.sh`

## Le message en une phrase

Vous avez écrit `x[0]` ou `x["nom"]` alors que `x` vaut `None`. Les crochets ne sont pas le problème :
il faut trouver **pourquoi** `x` vaut `None`.

## Ce que montre l'exemple

1. L'erreur exacte, et la ligne soulignée par `^` (Python 3.11+).
2. Une fonction qui oublie le `return` → elle renvoie `None`.
3. `notes = notes.sort()` → `sort()` trie sur place et renvoie `None` ; utilisez `notes.sort()` seul ou `sorted(notes)`.
4. `dict.get("cle")` renvoie `None` si la clé manque → valeur par défaut `get("cle", {})` ou test `is None`.
5. `re.match()` renvoie `None` si le motif n'est pas au début du texte → `re.search()` + test.
6. Une recherche qui ne trouve rien (comme `find()` de BeautifulSoup) → tester avant d'utiliser.
7. Les cousines : `'NoneType' object has no attribute`, `is not iterable`, `has no len()` : même cause.

**Vidéo :** https://youtu.be/6j9egx52Pqo

Données fictives. Code libre (licence MIT). Blog : https://mondo-facto.blogspot.com
