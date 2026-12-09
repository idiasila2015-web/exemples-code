/* =====================================================================
   SQL Server : supprimer les doublons en gardant UNE seule ligne
   Exemple Mondo Facto — données 100 % fictives — licence MIT
   Testé avec SQL Server 2022 ; marche dès SQL Server 2008 (ROW_NUMBER, CTE).
   À lancer dans une base de TEST (lancer.bat utilise tempdb).
   ===================================================================== */
SET NOCOUNT ON;

IF OBJECT_ID('dbo.Contacts_demo') IS NOT NULL DROP TABLE dbo.Contacts_demo;
IF OBJECT_ID('dbo.Ventes_demo')   IS NOT NULL DROP TABLE dbo.Ventes_demo;

-- 0. Une table de contacts fictifs, avec des doublons sur l'e-mail
CREATE TABLE dbo.Contacts_demo (
    Id          INT IDENTITY(1,1) PRIMARY KEY,
    Nom         NVARCHAR(50)  NOT NULL,
    Email       NVARCHAR(100) NOT NULL,
    Inscription DATE          NOT NULL
);
INSERT INTO dbo.Contacts_demo (Nom, Email, Inscription) VALUES
 (N'Lina Exemple',   N'lina@exemple.test',   '2025-01-10'),
 (N'Karim Fictif',   N'karim@exemple.test',  '2025-02-03'),
 (N'Lina Exemple',   N'lina@exemple.test',   '2025-03-15'),  -- doublon de 1
 (N'Sami Modèle',    N'sami@exemple.test',   '2025-03-20'),
 (N'Karim Fictif',   N'KARIM@exemple.test',  '2025-04-01'),  -- doublon de 2 (majuscules)
 (N'Lina Exemple',   N'lina@exemple.test',   '2025-05-30'),  -- doublon de 1
 (N'Nora Test',      N'nora@exemple.test',   '2025-06-12'),
 (N'Sami Modèle',    N'  sami@exemple.test', '2025-07-08');  -- doublon de 4 (espaces devant)

PRINT N'--- 0. La table au départ (8 lignes)';
SELECT Id, Nom, Email, Inscription FROM dbo.Contacts_demo ORDER BY Id;

-- 1. Trouver les doublons : GROUP BY + HAVING
PRINT N'--- 1. Les e-mails en double (GROUP BY / HAVING)';
SELECT Email, COUNT(*) AS Nb
FROM dbo.Contacts_demo
GROUP BY Email
HAVING COUNT(*) > 1;
-- Piège : « KARIM@ » est regroupé avec « karim@ » (classement insensible à la casse,
-- le cas par défaut), mais « ␣␣sami@ » ne l'est PAS : les espaces DEVANT comptent.

-- 2. Numéroter chaque ligne dans son groupe de doublons : ROW_NUMBER()
--    On nettoie la clé (LTRIM/RTRIM + LOWER) ; ORDER BY choisit la ligne GARDÉE (n° 1) :
--    ici la plus ancienne inscription. Pour garder la plus récente : ORDER BY Inscription DESC.
PRINT N'--- 2. Aperçu : les lignes qui seraient supprimées (n > 1)';
WITH Numerotees AS (
    SELECT Id, Nom, Email, Inscription,
           ROW_NUMBER() OVER (PARTITION BY LOWER(LTRIM(RTRIM(Email)))
                              ORDER BY Inscription, Id) AS n
    FROM dbo.Contacts_demo
)
SELECT Id, Nom, Email, Inscription, n FROM Numerotees WHERE n > 1 ORDER BY Id;

-- 3. Supprimer : DELETE directement sur la CTE, dans une transaction
PRINT N'--- 3. Suppression dans une transaction';
BEGIN TRANSACTION;

WITH Numerotees AS (
    SELECT ROW_NUMBER() OVER (PARTITION BY LOWER(LTRIM(RTRIM(Email)))
                              ORDER BY Inscription, Id) AS n
    FROM dbo.Contacts_demo
)
DELETE FROM Numerotees WHERE n > 1;

PRINT CONCAT(N'Lignes supprimées : ', @@ROWCOUNT);
-- Contrôle avant de valider : il doit rester 1 ligne par e-mail
IF EXISTS (SELECT 1 FROM dbo.Contacts_demo
           GROUP BY LOWER(LTRIM(RTRIM(Email))) HAVING COUNT(*) > 1)
BEGIN
    ROLLBACK TRANSACTION;  PRINT N'Il reste des doublons : annulé (ROLLBACK).';
END
ELSE
BEGIN
    COMMIT TRANSACTION;    PRINT N'Contrôle OK : validé (COMMIT).';
END

PRINT N'--- 4. La table après (1 ligne par e-mail, la plus ancienne gardée)';
SELECT Id, Nom, Email, Inscription FROM dbo.Contacts_demo ORDER BY Id;

-- 5. Empêcher les nouveaux doublons : un index UNIQUE
UPDATE dbo.Contacts_demo SET Email = LOWER(LTRIM(RTRIM(Email)));  -- on range les e-mails d'abord
CREATE UNIQUE INDEX UX_Contacts_demo_Email ON dbo.Contacts_demo (Email);
PRINT N'--- 5. Index UNIQUE créé : un nouveau doublon est refusé';
BEGIN TRY
    INSERT INTO dbo.Contacts_demo (Nom, Email, Inscription)
    VALUES (N'Lina Exemple', N'lina@exemple.test', '2025-08-01');
END TRY
BEGIN CATCH
    PRINT CONCAT(N'Refusé, erreur ', ERROR_NUMBER(), N' (clé en double)');
END CATCH;

-- 6. Bonus : table SANS clé primaire, lignes 100 % identiques
--    DELETE ... WHERE ne peut pas viser « une seule des deux » ; la CTE, si.
CREATE TABLE dbo.Ventes_demo (Ticket INT, Article NVARCHAR(30), Qte INT);
INSERT INTO dbo.Ventes_demo VALUES
 (101, N'Stylo', 2), (101, N'Stylo', 2), (102, N'Cahier', 1),
 (103, N'Gomme', 5), (103, N'Gomme', 5), (103, N'Gomme', 5);

WITH Numerotees AS (
    SELECT ROW_NUMBER() OVER (PARTITION BY Ticket, Article, Qte ORDER BY (SELECT NULL)) AS n
    FROM dbo.Ventes_demo
)
DELETE FROM Numerotees WHERE n > 1;
PRINT CONCAT(N'--- 6. Lignes identiques sans clé : ', @@ROWCOUNT, N' supprimées, il en reste :');
SELECT Ticket, Article, Qte FROM dbo.Ventes_demo ORDER BY Ticket;

-- Ménage : on ne laisse rien dans la base
DROP TABLE dbo.Contacts_demo;
DROP TABLE dbo.Ventes_demo;
PRINT N'--- Fin (tables de démonstration supprimées)';
