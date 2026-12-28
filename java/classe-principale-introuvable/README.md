# Java : corriger « Erreur : impossible de trouver ou de charger la classe principale »

En anglais : `Error: Could not find or load main class`. Exemple complet et testé (JDK 21 et JDK 17), sans bibliothèque :
le programme lance de **vraies** commandes `javac`, `java` et `jar`, montre la réponse de Java, puis la commande corrigée.

| Fichier | Rôle |
|---|---|
| `ClassePrincipale.java` | le programme commenté (7 cas) |
| `sources/` | les petites classes lancées par l'exemple (sans package, avec package, avec bibliothèque, sans `main`) |
| `lancer.bat` / `lancer.sh` | compile et lance l'exemple (Windows / Linux-macOS) |
| `sortie_attendue.txt` | ce que vous devez obtenir sous Windows |

## Lancer

- **Windows** : double-cliquez sur `lancer.bat` (un JDK 17 ou plus récent doit être installé).
- **Linux / macOS** : `sh lancer.sh` (le séparateur du classpath affiché est alors `:` au lieu de `;`).

Tout se passe dans le dossier `bac_a_sable`, que vous pouvez supprimer ensuite.

## Ce que montre l'exemple

1. `java Bonjour.class` → écrire `java Bonjour`, sans extension.
2. Classe dans un package (`wrong name: com/exemple/Facture`) → depuis la racine : `java com.exemple.Facture`.
3. Les `.class` sont ailleurs → `java -cp dossier com.exemple.Facture`.
4. `-cp lib/outils.jar` sans le point → `-cp ".;lib/outils.jar"` (Windows) ou `-cp ".:lib/outils.jar"` (Linux, macOS).
5. Espace dans le chemin → mettre le chemin entre guillemets.
6. `aucun attribut manifest principal dans app.jar` → créer le jar avec `--main-class`.
7. `la méthode principale est introuvable` → il manque `public static void main(String[] args)`.

**Vidéo :** https://youtu.be/oNwFUmO1n6Q

Données fictives. Code libre (licence MIT). Blog : https://mondo-facto.blogspot.com
