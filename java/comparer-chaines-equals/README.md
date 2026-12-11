# Java : comparer deux chaînes (== ou equals ?)

Exemple complet et testé (Java 21 ; fonctionne dès Java 11), sans aucune bibliothèque : pourquoi `==` renvoie parfois
`false` alors que les deux textes sont identiques, et comment comparer correctement.

| Fichier | Rôle |
|---|---|
| `ComparerChaines.java` | le programme commenté (7 cas) |
| `lancer.bat` / `lancer.sh` | compile et lance l'exemple (Windows / Linux-macOS) |
| `sortie_attendue.txt` | ce que vous devez obtenir |

## Lancer

- **Windows** : double-cliquez sur `lancer.bat` (un JDK 11 ou plus récent doit être installé).
- **Linux / macOS** : `sh lancer.sh`

## Ce que montre l'exemple

1. `==` compare les **références** (est-ce le même objet ?), `equals` compare le **contenu**.
2. « Différent de » s'écrit `!a.equals(b)`, jamais `a != b`.
3. `equalsIgnoreCase` ignore les majuscules.
4. Avec une variable `null` : `"oui".equals(reponse)` ou `Objects.equals(a, b)` ne plantent pas.
5. `strip()` enlève les espaces invisibles au début et à la fin avant de comparer.
6. Trier : `compareTo` suit les codes Unicode (« école » après « zèbre »), `Collator` suit l'alphabet français.
7. Le même piège avec `Integer` : `==` semble marcher jusqu'à 127, puis échoue à 128.

**Tutoriel écrit pas à pas :** https://mondo-facto.blogspot.com/2026/12/java-comparer-deux-chaines-ou-equals-le.html

**Vidéo (1 min 26) :** https://youtu.be/Zk1izlUQwms

Données fictives. Code libre (licence MIT). Blog : https://mondo-facto.blogspot.com
