# SQL Server : corriger « La conversion d'un type de données varchar en type de données datetime a créé une valeur hors limites »

Exemple complet et testé (SQL Server 2022 ; `TRY_CONVERT` demande SQL Server 2012 ou plus récent) pour comprendre
et corriger les deux erreurs de date les plus fréquentes :

- **erreur 242** : « La conversion d'un type de données varchar en type de données datetime a créé une valeur hors limites »
  (en anglais : *The conversion of a varchar data type to a datetime data type resulted in an out-of-range value*) ;
- **erreur 241** : « Échec de la conversion de la date et/ou de l'heure à partir d'une chaîne de caractères »
  (*Conversion failed when converting date and/or time from character string*).

Le script crée sa propre table **fictive** (`Import_demo`) et la supprime à la fin : lancez-le dans une base de test
(`lancer.bat` utilise `tempdb`).

| Fichier | Rôle |
|---|---|
| `dates.sql` | le script T-SQL commenté |
| `lancer.bat` / `lancer.sh` | lance l'exemple avec `sqlcmd` (Windows / Linux-macOS) |
| `sortie_attendue.txt` | ce que vous devez obtenir |

## Lancer

- **Double-cliquez sur `lancer.bat`** (SQL Server installé sur le PC, connexion Windows). SQL Server Express :
  remplacez `localhost` par `localhost\SQLEXPRESS`.
- Ou ouvrez `dates.sql` dans **SSMS** (ou Azure Data Studio / VS Code), choisissez une base de test, puis F5.

## Ce que montre l'exemple

1. **La cause** : SQL Server lit `'25/12/2026'` selon la **langue de la connexion** (`SET LANGUAGE`, qui fixe
   `SET DATEFORMAT`). En `us_english` l'ordre est mois/jour/année : le « mois 25 » n'existe pas → erreur 242.
   Pire : `'05/12/2026'` devient le **12 mai** sans aucune erreur.
2. Même en français, `'2026-12-25'` converti en **datetime** plante, et `'2026-12-05'` devient le 12 mai :
   avec `datetime`, le format AAAA-MM-JJ avec tirets dépend lui aussi de la langue.
3. **Correction 1** : écrire les dates au format **`'AAAAMMJJ'`** (sans tirets) ou **`'AAAA-MM-JJThh:mm:ss'`** :
   lus pareil quelle que soit la langue. Avec les types **`date`** et **`datetime2`**, `'AAAA-MM-JJ'` est sûr.
4. **Correction 2** : pour du texte jj/mm/aaaa, `CONVERT(date, texte, 103)` (103 = jj/mm/aaaa, 101 = mm/jj/aaaa,
   104 = jj.mm.aaaa, 112 = aaaammjj).
5. **Correction 3** : `TRY_CONVERT` renvoie `NULL` au lieu de planter → on liste les lignes à corriger
   (31 février, « demain »…). Piège : une **chaîne vide** donne le 1er janvier 1900, d'où `NULLIF(..., '')`.
6. Ajouter une vraie colonne `date`, la remplir, et marquer les lignes « à corriger ».

## Pièges

- Ne changez pas la langue du serveur pour « réparer » : le code doit marcher quelle que soit la connexion.
- Depuis une application (C#, Java, Python, PHP…), passez la date en **paramètre typé**, jamais en texte concaténé.
- Stockez les dates dans une colonne `date` / `datetime2`, pas en `varchar`.

Documentation officielle : https://learn.microsoft.com/fr-fr/sql/t-sql/functions/cast-and-convert-transact-sql ,
https://learn.microsoft.com/fr-fr/sql/t-sql/data-types/datetime-transact-sql ,
https://learn.microsoft.com/fr-fr/sql/t-sql/statements/set-dateformat-transact-sql ,
https://learn.microsoft.com/fr-fr/sql/t-sql/functions/try-convert-transact-sql

Données fictives. Code libre (licence MIT).

**Vidéo :** https://youtu.be/g_ZR1ju7S6Q

**Tutoriel écrit pas à pas (explications, pièges, FAQ) :** https://mondo-facto.blogspot.com/2026/12/sql-server-la-conversion-dun-type-de.html
