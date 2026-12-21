# Java : Scanner « saute » le nextLine() après nextInt()

Exemple complet et testé (JDK 21, marche dès Java 11), sans bibliothèque : pourquoi `nextLine()` renvoie une chaîne
vide juste après `nextInt()`, et comment lire proprement les saisies au clavier.

| Fichier | Rôle |
|---|---|
| `ScannerNextLine.java` | le programme commenté (7 cas + saisie réelle) |
| `lancer.bat` / `lancer.sh` | compile et lance l'exemple (Windows / Linux-macOS) |
| `sortie_attendue.txt` | ce que vous devez obtenir |

## Lancer

- **Windows** : double-cliquez sur `lancer.bat` (un JDK 11 ou plus récent doit être installé).
- **Linux / macOS** : `sh lancer.sh`
- **Taper vous-même** : `lancer.bat clavier` ou `sh lancer.sh clavier`

Les saisies sont simulées par un texte (`"\n"` = la touche Entrée) pour que la sortie soit toujours la même.

## Le problème en une phrase

`nextInt()` lit le nombre mais laisse la touche **Entrée** dans le tampon ; le `nextLine()` suivant lit cette fin de
ligne et renvoie `""`.

## Ce que montre l'exemple

1. Le piège : le nom est « sauté ».
2. Pourquoi : ce qui reste après `25` sur la ligne.
3. Solution 1 : un `nextLine()` en plus après `nextInt()`.
4. Solution 2 (recommandée) : tout lire avec `nextLine()` puis `Integer.parseInt(ligne.trim())`.
5. `InputMismatchException` et la boucle infinie quand le mot invalide reste dans le tampon ; la bonne boucle de saisie.
6. `nextDouble()` dépend de la langue du PC (`12,5` ou `12.5`) : `useLocale`, `replace(',', '.')`.
7. Un seul `Scanner` pour tout le programme (`NoSuchElementException: No line found`), ne pas fermer `System.in`.

**Vidéo :** https://youtu.be/TQg7PM1K1Ic

Données fictives. Code libre (licence MIT). Blog : https://mondo-facto.blogspot.com
