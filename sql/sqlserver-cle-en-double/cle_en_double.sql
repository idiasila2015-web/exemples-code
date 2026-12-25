/* =====================================================================================
   SQL Server : corriger « Violation de la contrainte PRIMARY KEY … Impossible d'insérer
   une clé en double » (Cannot insert duplicate key) — erreurs 2627 et 2601.

   Exemple Mondo Tutos — https://mondo-facto.blogspot.com — données 100 % fictives.
   Testé avec SQL Server 2022. Le script crée ses propres tables (Clients_demo,
   Import_demo, Commandes_demo) et les supprime à la fin : utilisez une base de test.
   ===================================================================================== */
SET NOCOUNT ON;
SET LANGUAGE us_english;
DROP TABLE IF EXISTS dbo.Clients_demo, dbo.Import_demo, dbo.Commandes_demo;

CREATE TABLE dbo.Clients_demo (
    Code  varchar(10) COLLATE French_CI_AS NOT NULL CONSTRAINT PK_Clients_demo PRIMARY KEY,
    Nom   nvarchar(50) NOT NULL,
    Email varchar(100) COLLATE French_CI_AS NOT NULL
);
CREATE UNIQUE INDEX UX_Clients_demo_Email ON dbo.Clients_demo (Email);
INSERT INTO dbo.Clients_demo VALUES
 ('C001', N'Atelier Nour',  'nour@exemple.test'),
 ('C002', N'Café Yasmine',  'yasmine@exemple.test');

CREATE TABLE dbo.Import_demo (Ligne int, Code varchar(10) COLLATE French_CI_AS, Nom nvarchar(50), Email varchar(100));
INSERT INTO dbo.Import_demo VALUES
 (1, 'C002', N'Café Yasmine & Fils', 'contact@yasmine.test'),   -- existe déjà dans la table
 (2, 'C003', N'Dépôt Karim',         'karim@exemple.test'),
 (3, 'c003', N'Dépôt Karim SARL',    'karim@exemple.test'),     -- doublon DANS le fichier (c = C)
 (4, 'C004', N'Épicerie Lina',       'lina@exemple.test');

-- 1. L'ERREUR 2627 : une seule clé déjà prise et TOUT l'INSERT est annulé.
PRINT N'--- 1. INSERT ... SELECT des 4 lignes importées';
BEGIN TRY
    INSERT INTO dbo.Clients_demo (Code, Nom, Email)
    SELECT Code, Nom, Email FROM dbo.Import_demo ORDER BY Ligne;
END TRY
BEGIN CATCH
    PRINT CONCAT(N'Erreur ', ERROR_NUMBER(), N' : ', ERROR_MESSAGE());
END CATCH;
DECLARE @n int = (SELECT COUNT(*) FROM dbo.Clients_demo);
PRINT CONCAT(N'Lignes dans Clients_demo : ', @n, N'  <- rien n''est ajouté');

-- Le même message en français (il dépend de la langue de la connexion) :
SET LANGUAGE Français;
BEGIN TRY
    INSERT INTO dbo.Clients_demo VALUES ('C001', N'Autre client', 'autre@exemple.test');
END TRY
BEGIN CATCH
    PRINT CONCAT(N'Erreur ', ERROR_NUMBER(), N' : ', ERROR_MESSAGE());
END CATCH;
SET LANGUAGE us_english;

-- 2. L'ERREUR 2601 : même problème, mais sur un index UNIQUE (ici l'e-mail).
PRINT N'--- 2. Code nouveau, mais e-mail déjà pris';
BEGIN TRY
    INSERT INTO dbo.Clients_demo VALUES ('C009', N'Nouveau client', 'nour@exemple.test');
END TRY
BEGIN CATCH
    PRINT CONCAT(N'Erreur ', ERROR_NUMBER(), N' : ', ERROR_MESSAGE());
END CATCH;

-- 3. TROUVER les doublons. Deux endroits à vérifier : la table ET le fichier lui-même.
PRINT N'--- 3a. Clés du fichier déjà présentes dans la table';
SELECT i.Ligne, i.Code, c.Nom AS Nom_en_base, i.Nom AS Nom_importe
FROM dbo.Import_demo AS i
JOIN dbo.Clients_demo AS c ON c.Code = i.Code;

PRINT N'--- 3b. Clés répétées dans le fichier';
SELECT UPPER(MIN(Code)) AS Code, COUNT(*) AS Nb, MIN(Ligne) AS Premiere, MAX(Ligne) AS Derniere
FROM dbo.Import_demo
GROUP BY Code
HAVING COUNT(*) > 1;
--    c003 et C003 sont la MÊME clé : le classement French_CI_AS ignore la casse (CI).

-- 4. CORRECTION 1 : n'ajouter que les clés absentes, une seule fois chacune.
PRINT N'--- 4. NOT EXISTS + ROW_NUMBER (essai, puis annulé)';
BEGIN TRANSACTION;
WITH Tri AS (
    SELECT UPPER(Code) AS Code, Nom, Email,
           ROW_NUMBER() OVER (PARTITION BY Code ORDER BY Ligne DESC) AS rn   -- 1 = la dernière ligne
    FROM dbo.Import_demo
)
INSERT INTO dbo.Clients_demo (Code, Nom, Email)
SELECT t.Code, t.Nom, t.Email
FROM Tri AS t
WHERE t.rn = 1
  AND NOT EXISTS (SELECT 1 FROM dbo.Clients_demo AS c WHERE c.Code = t.Code);
PRINT CONCAT(N'Lignes ajoutées : ', @@ROWCOUNT);
SELECT Code, Nom FROM dbo.Clients_demo ORDER BY Code;
ROLLBACK;

-- 5. CORRECTION 2 : mettre à jour si la clé existe, sinon insérer (« upsert »).
PRINT N'--- 5. UPDATE puis INSERT dans une transaction';
SET XACT_ABORT ON;
BEGIN TRANSACTION;
SELECT UPPER(Code) AS Code, Nom, Email INTO #Propre
FROM (SELECT *, ROW_NUMBER() OVER (PARTITION BY Code ORDER BY Ligne DESC) AS rn FROM dbo.Import_demo) AS x
WHERE rn = 1;

UPDATE c SET c.Nom = p.Nom, c.Email = p.Email
FROM dbo.Clients_demo AS c WITH (UPDLOCK, HOLDLOCK)
JOIN #Propre AS p ON p.Code = c.Code;
PRINT CONCAT(N'Mises à jour : ', @@ROWCOUNT);

INSERT INTO dbo.Clients_demo (Code, Nom, Email)
SELECT p.Code, p.Nom, p.Email FROM #Propre AS p
WHERE NOT EXISTS (SELECT 1 FROM dbo.Clients_demo AS c WITH (UPDLOCK, HOLDLOCK) WHERE c.Code = p.Code);
PRINT CONCAT(N'Ajouts : ', @@ROWCOUNT);
COMMIT;
SET XACT_ABORT OFF;
SELECT Code, Nom, Email FROM dbo.Clients_demo ORDER BY Code;

-- 6. NUMÉRO AUTOMATIQUE : IDENTITY, et le compteur en retard (après une reprise de données).
PRINT N'--- 6. Compteur IDENTITY en retard';
CREATE TABLE dbo.Commandes_demo (
    Id      int IDENTITY(1,1) NOT NULL CONSTRAINT PK_Commandes_demo PRIMARY KEY,
    Libelle nvarchar(30) NOT NULL
);
INSERT INTO dbo.Commandes_demo (Libelle) VALUES (N'Commande A'), (N'Commande B'), (N'Commande C');
DBCC CHECKIDENT (N'dbo.Commandes_demo', RESEED, 1) WITH NO_INFOMSGS;    -- on simule le retard
BEGIN TRY
    INSERT INTO dbo.Commandes_demo (Libelle) VALUES (N'Commande D');
END TRY
BEGIN CATCH
    PRINT CONCAT(N'Erreur ', ERROR_NUMBER(), N' : ', ERROR_MESSAGE());
END CATCH;
--    Réparation : sans valeur, RESEED recale le compteur sur le plus grand Id de la table.
DBCC CHECKIDENT (N'dbo.Commandes_demo', RESEED) WITH NO_INFOMSGS;
INSERT INTO dbo.Commandes_demo (Libelle) VALUES (N'Commande D');
SELECT Id, Libelle FROM dbo.Commandes_demo ORDER BY Id;

-- 7. FILET DE SÉCURITÉ : deux utilisateurs peuvent insérer la même clé au même instant.
PRINT N'--- 7. TRY ... CATCH sur 2627 et 2601';
BEGIN TRY
    INSERT INTO dbo.Clients_demo VALUES ('C004', N'Doublon', 'doublon@exemple.test');
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() IN (2627, 2601)
        PRINT N'Ce client existe déjà : rien n''a été ajouté.';
    ELSE
        THROW;      -- toute autre erreur doit rester visible
END CATCH;

-- Ménage
DROP TABLE #Propre;
DROP TABLE dbo.Clients_demo, dbo.Import_demo, dbo.Commandes_demo;
PRINT N'--- Fin : tables de démonstration supprimées';
