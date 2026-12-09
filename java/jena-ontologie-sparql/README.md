# Apache Jena en Java : charger une ontologie OWL, SPARQL et raisonneur

Exemple complet et testé (Apache Jena 6.3.0, Java 21) : on charge une petite ontologie de bibliothèque,
on l'interroge en SPARQL, puis un raisonneur OWL **déduit** qui est *Auteur* et qui est *Lecteur*.

| Fichier | Rôle |
|---|---|
| `donnees/bibliotheque.ttl` | l'ontologie (Turtle) : classes, propriétés, 2 classes définies, individus fictifs |
| `src/main/java/exemple/PremierPasJena.java` | le programme Java commenté |
| `pom.xml` | dépendance Maven `apache-jena-libs` 6.3.0 |
| `lancer.bat` / `lancer.sh` | lancer sans Maven |
| `sortie_attendue.txt` | ce que vous devez obtenir |

## Lancer

**Avec Maven :**
```
mvn -q compile exec:java
```

**Sans Maven :** téléchargez Apache Jena sur https://jena.apache.org/download/ , décompressez-le,
puis indiquez son dossier dans `JENA_HOME` et lancez `lancer.bat` (Windows) ou `sh lancer.sh`.

## Ce que montre l'exemple

1. `RDFDataMgr.loadModel(...)` charge le fichier (40 triplets).
2. La requête « qui est Auteur ? » ne renvoie **rien** sur les données brutes : personne n'est déclaré Auteur.
3. Avec `ReasonerRegistry.getOWLReasoner()`, la même requête renvoie **:Lina** et **:Nadia**, car
   `Auteur ≡ Personne ⊓ ∃aEcrit.Livre`. De même, les Lecteurs sont **:Karim** et **:Lina**.
4. `:LeVoyage` est un `Roman`, donc aussi un `Livre` (sous-classe).
5. `validate()` confirme que l'ontologie est cohérente.

**Vidéo (2 min 19) :** https://youtu.be/m4aQhf1eE98

Données fictives. Code libre (licence MIT). **Tutoriel écrit pas à pas (explications, pièges, FAQ) :** https://mondo-facto.blogspot.com/2026/12/apache-jena-en-java-charger-une.html
