# SQL Server : supprimer les doublons en gardant une seule ligne (ROW_NUMBER + CTE)

Exemple complet et testé (SQL Server 2022, fonctionne dès SQL Server 2008) : trouver les doublons, voir **avant**
ce qui sera supprimé, supprimer dans une transaction contrôlée, puis empêcher les nouveaux doublons.

Le script crée ses propres tables **fictives** (`Contacts_demo`, `Ventes_demo`) et les supprime à la fin :
lancez-le dans une base de test (`lancer.bat` utilise `tempdb`).

| Fichier | Rôle |
|---|---|
| `doublons.sql` | le script T-SQL commenté |
| `lancer.bat` / `lancer.sh` | lance l'exemple avec `sqlcmd` (Windows / Linux-macOS) |
| `sortie_attendue.txt` | ce que vous devez obtenir |

## Lancer

- **Double-cliquez sur `lancer.bat`** (SQL Server installé sur le PC, connexion Windows). SQL Server Express :
  remplacez `localhost` par `localhost\SQLEXPRESS`.
- Ou ouvrez `doublons.sql` dans **SSMS** (ou Azure Data Studio / VS Code), choisissez une base de test, puis F5.

## Ce que montre l'exemple

1. `GROUP BY ... HAVING COUNT(*) > 1` pour **trouver** les doublons.
2. `ROW_NUMBER() OVER (PARTITION BY <colonnes du doublon> ORDER BY <ligne à garder>)` : la ligne n° 1 de chaque
   groupe est gardée. `ORDER BY Inscription` garde la plus ancienne, `ORDER BY Inscription DESC` la plus récente.
3. **Aperçu** avec un `SELECT ... WHERE n > 1` avant tout `DELETE`.
4. `DELETE` directement sur la CTE, dans `BEGIN TRANSACTION`, avec un contrôle puis `COMMIT` ou `ROLLBACK`.
5. Un **index UNIQUE** pour que le problème ne revienne pas (erreur 2601 sur un nouveau doublon).
6. Bonus : table **sans clé primaire** et lignes 100 % identiques — la CTE sait n'en supprimer qu'une partie.

## Pièges

- **Espaces devant** : `'  sami@...'` n'est pas égal à `'sami@...'` → nettoyez la clé avec `LTRIM(RTRIM(...))`
  (`TRIM` n'existe qu'à partir de SQL Server 2017).
- **Majuscules** : avec le classement par défaut (insensible à la casse), `KARIM@` = `karim@` ; sur une base en
  classement sensible à la casse, ajoutez `LOWER(...)` comme dans l'exemple.
- **`DELETE ... WHERE Email = ...`** supprime **toutes** les copies, y compris celle à garder.
- **Pas d'`ORDER BY` réfléchi** dans `ROW_NUMBER` = la ligne gardée est imprévisible.
- Faites toujours une **sauvegarde** de la table (ou de la base) avant de nettoyer de vraies données.

Documentation officielle : https://learn.microsoft.com/fr-fr/sql/t-sql/functions/row-number-transact-sql
et https://learn.microsoft.com/fr-fr/troubleshoot/sql/database-design/remove-duplicate-rows-sql-server-tab

Données fictives. Code libre (licence MIT). **Tutoriel écrit pas à pas :** https://mondo-facto.blogspot.com/2026/12/sql-server-supprimer-les-doublons-en.html

**Vidéo :** https://youtu.be/k82Jrzd06jI
