# Java : comprendre et corriger « Exception in thread "main" »

Exemple complet et testé (Java 21 ; fonctionne dès Java 11, messages détaillés des `NullPointerException` dès Java 14),
sans aucune bibliothèque. Chaque cas provoque une **vraie** exception, affiche sa trace, puis montre la correction.

| Fichier | Rôle |
|---|---|
| `TraceErreurs.java` | le programme commenté (5 cas) |
| `lancer.bat` / `lancer.sh` | compile et lance l'exemple (Windows / Linux-macOS) |
| `sortie_attendue.txt` | ce que vous devez obtenir |

## Lancer

- **Windows** : double-cliquez sur `lancer.bat` (un JDK 11 ou plus récent doit être installé).
- **Linux / macOS** : `sh lancer.sh`
- Pour voir un **vrai plantage** (sans try/catch) : `lancer.bat plante` ou `sh lancer.sh plante`.

## Lire une trace en 3 questions

1. **Quoi ?** La 1re ligne : le type d'exception et son message (`NullPointerException: ... because "article" is null`).
2. **Où ?** La 1re ligne `at ...` qui parle de **votre** classe : fichier et numéro de ligne (`TraceErreurs.java:51`).
   Les lignes `java.base/...` sont dans Java lui-même : on les saute.
3. **Pourquoi ?** S'il y a un `Caused by:`, la vraie cause est la **dernière** ; cherchez-y encore votre classe.

## Ce que montre l'exemple

1. `NullPointerException` : une variable vaut `null` → tester `null` avant de l'utiliser.
2. `ArrayIndexOutOfBoundsException: Index 0 out of bounds for length 0` sur `args[0]` → le programme a été lancé sans
   argument : vérifier `args.length`.
3. `NumberFormatException: For input string: "12 "` → `strip()` puis `try/catch`.
4. `ArithmeticException: / by zero` → tester le diviseur.
5. `Caused by` : une exception en enveloppe une autre.

## Deux erreurs qui ne viennent pas du code

- `Erreur : impossible de trouver ou de charger la classe principale TraceErreurs.class` (en anglais :
  `Could not find or load main class`) → on lance `java TraceErreurs`, **sans** `.class`, depuis le bon dossier (`-cp classes`).
- `java.lang.Error: Unresolved compilation problem` (Eclipse) → le code ne compile pas : corrigez d'abord les erreurs
  soulignées en rouge.

**Tutoriel écrit pas à pas :** sur le blog https://mondo-facto.blogspot.com (libellé Java)

**Vidéo (1 min 27) :** https://youtu.be/GJTalEQlBMs

Données fictives. Code libre (licence MIT). Blog : https://mondo-facto.blogspot.com

**Tutoriel écrit pas à pas (explications, pièges, FAQ) :** https://mondo-facto.blogspot.com/2026/12/java-exception-in-thread-main-lire-la.html
