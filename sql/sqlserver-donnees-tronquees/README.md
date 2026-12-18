# SQL Server : corriger « Les données de chaîne ou binaires seraient tronquées » (erreurs 2628 et 8152)

Exemple complet et testé (SQL Server 2022) : comprendre l'erreur **« String or binary data would be truncated »**,
trouver **toutes** les lignes trop longues, éviter la troncature silencieuse, puis corriger (agrandir la colonne,
nettoyer la donnée, ou couper exprès en gardant une trace).

Le script crée ses propres tables **fictives** (`Clients_demo`, `Import_demo`) et les supprime à la fin :
lancez-le dans une base de test (`lancer.bat` utilise `tempdb`).

| Fichier | Rôle |
|---|---|
| `tronquees.sql` | le script T-SQL commenté |
| `lancer.bat` / `lancer.sh` | lance l'exemple avec `sqlcmd` (Windows / Linux-macOS) |
| `sortie_attendue.txt` | ce que vous devez obtenir |

## Lancer

- **Double-cliquez sur `lancer.bat`** (SQL Server installé sur le PC, connexion Windows). SQL Server Express :
  remplacez `localhost` par `localhost\SQLEXPRESS`.
- Ou ouvrez `tronquees.sql` dans **SSMS** (ou VS Code / Azure Data Studio), choisissez une base de test, puis F5.

## Ce que montre l'exemple

1. Une seule valeur trop longue annule **tout** l'`INSERT ... SELECT` (erreur 2628, en anglais puis en français).
2. Le message ne cite que la **première** valeur fautive → requête avec `LEN()` et `COL_LENGTH()` pour les lister toutes
   (attention : `COL_LENGTH` compte en **octets**, `nvarchar` = 2 octets par caractère).
3. **Le piège** : une variable, un `CAST` ou un `DECLARE @x varchar` sans taille (= 1 caractère) coupent **sans erreur**.
4. Correction 1 : `ALTER TABLE ... ALTER COLUMN` pour agrandir (en redisant `NOT NULL`).
5. Correction 2 : nettoyer la donnée (espaces, +33, zéro du code postal) dans une transaction.
6. Correction 3 : `LEFT()` pour couper volontairement, en signalant les lignes coupées.

## Erreur 8152 ou 2628 ?

- **8152** « String or binary data would be truncated. » : ancien message, sans le nom de la colonne.
- **2628** : même erreur avec la table, la colonne et la valeur tronquée. Par défaut depuis SQL Server 2019 en niveau de
  compatibilité 150 ou plus (`VERBOSE_TRUNCATION_WARNINGS = ON`) ; sur 2016 SP2 / 2017, avec l'indicateur de trace 460.

## Pièges

- **`SET ANSI_WARNINGS OFF`** fait disparaître l'erreur… en coupant les données sans rien dire : ce n'est pas une solution.
- Les espaces **à la fin** sont coupés sans erreur ; `LEN()` ne les compte pas (`DATALENGTH()` si).
- Le même texte peut tenir en `nvarchar` et pas en `varchar` avec un classement UTF-8 (accents = 2 octets).
- Faites une **sauvegarde** avant `ALTER COLUMN` sur une vraie table.

Documentation officielle : https://learn.microsoft.com/fr-fr/sql/t-sql/statements/alter-database-scoped-configuration-transact-sql
(VERBOSE_TRUNCATION_WARNINGS) et https://learn.microsoft.com/fr-fr/sql/t-sql/data-types/char-and-varchar-transact-sql

Données fictives. Code libre (licence MIT).

**Vidéo :** https://youtu.be/HaGKczIhXtQ
