# SQL Server : corriger « Violation de la contrainte PRIMARY KEY … Impossible d'insérer une clé en double » (erreurs 2627 et 2601)

Exemple complet et testé (SQL Server 2022) : comprendre **« Violation of PRIMARY KEY constraint … Cannot insert duplicate
key in object »**, trouver les doublons, puis corriger (ajouter seulement les clés absentes, mettre à jour l'existant,
recaler un compteur `IDENTITY`).

Le script crée ses propres tables **fictives** (`Clients_demo`, `Import_demo`, `Commandes_demo`) et les supprime à la fin :
lancez-le dans une base de test (`lancer.bat` utilise `tempdb`).

| Fichier | Rôle |
|---|---|
| `cle_en_double.sql` | le script T-SQL commenté |
| `lancer.bat` / `lancer.sh` | lance l'exemple avec `sqlcmd` (Windows / Linux-macOS) |
| `sortie_attendue.txt` | ce que vous devez obtenir |

## Lancer

- **Double-cliquez sur `lancer.bat`** (SQL Server installé sur le PC, connexion Windows). SQL Server Express :
  remplacez `localhost` par `localhost\SQLEXPRESS`.
- Ou ouvrez `cle_en_double.sql` dans **SSMS** (ou VS Code), choisissez une base de test, puis F5.

## Ce que montre l'exemple

1. Une seule clé déjà prise annule **tout** l'`INSERT ... SELECT` (erreur 2627, en anglais puis en français).
2. L'erreur **2601** : même problème sur un index `UNIQUE` (ici l'e-mail).
3. Trouver les doublons aux **deux** endroits : entre le fichier et la table, et à l'intérieur du fichier.
4. Correction 1 : `ROW_NUMBER` + `NOT EXISTS`, pour n'ajouter que les clés absentes.
5. Correction 2 : `UPDATE` puis `INSERT` dans une transaction (« upsert »).
6. Compteur `IDENTITY` en retard : `DBCC CHECKIDENT ('table', RESEED)`.
7. `TRY ... CATCH` sur 2627 et 2601, `THROW` pour les autres erreurs.

## Pièges

- `c003` et `C003` sont la **même** clé avec un classement qui ignore la casse (`_CI_`).
- `SELECT MAX(Id) + 1` : deux utilisateurs peuvent obtenir le même numéro. Préférez `IDENTITY` ou une `SEQUENCE`.
- Ne supprimez pas la clé primaire pour « faire passer » l'import : les doublons entreraient dans la table.

Documentation officielle : https://learn.microsoft.com/fr-fr/sql/t-sql/database-console-commands/dbcc-checkident-transact-sql

Données fictives. Code libre (licence MIT).

**Vidéo :** https://youtu.be/fss3kaJ5QE0
