/* =====================================================================================
   SQL Server : corriger « Les données de chaîne ou binaires seraient tronquées »
   (String or binary data would be truncated) — erreurs 2628 et 8152.

   Exemple Mondo Tutos — https://mondo-facto.blogspot.com — données 100 % fictives.
   Testé avec SQL Server 2022 (niveau de compatibilité 160). Le message détaillé 2628
   (table, colonne, valeur) existe depuis SQL Server 2019 en niveau 150 ou plus.
   Le script crée ses propres tables (Clients_demo, Import_demo) et les supprime à la fin :
   lancez-le dans une base de test (lancer.bat utilise tempdb). Licence MIT.
   ===================================================================================== */
SET NOCOUNT ON;

-- 0. Une table « trop étroite » et des données importées (fichier CSV, Excel, formulaire).
IF OBJECT_ID(N'dbo.Clients_demo') IS NOT NULL DROP TABLE dbo.Clients_demo;
IF OBJECT_ID(N'dbo.Import_demo')  IS NOT NULL DROP TABLE dbo.Import_demo;
CREATE TABLE dbo.Clients_demo (
    Id         int IDENTITY PRIMARY KEY,
    Nom        nvarchar(15) NOT NULL,   -- 15 caractères au plus
    CodePostal char(5)      NOT NULL,   -- exactement 5 caractères
    Telephone  varchar(10)  NULL        -- 10 caractères au plus
);
CREATE TABLE dbo.Import_demo (          -- la table d'import accepte tout (texte long)
    Ligne int, Nom nvarchar(100), CodePostal varchar(20), Telephone varchar(30)
);
INSERT INTO dbo.Import_demo VALUES
 (1, N'Atelier Nour',             '75011', '0612345678'),
 (2, N'Boulangerie du Centre-Ville','69002', '0478000000'),   -- nom de 27 caractères
 (3, N'Café Yasmine',             '13001', '+33 6 12 34 56 78'), -- téléphone avec espaces
 (4, N'Dépôt Karim',              '1000',  '0123456789'),    -- 4 chiffres : accepté (complété par un espace)
 (5, N'Épicerie Lina',            '06000 ', '0493000000');   -- espace à la fin : accepté aussi
PRINT N'--- 0. Import : 5 lignes à copier dans Clients_demo';

-- 1. L'ERREUR : une seule valeur trop longue et TOUT l'INSERT est annulé.
PRINT N'--- 1. INSERT ... SELECT de toutes les lignes';
BEGIN TRY
    INSERT INTO dbo.Clients_demo (Nom, CodePostal, Telephone)
    SELECT Nom, CodePostal, Telephone FROM dbo.Import_demo ORDER BY Ligne;
END TRY
BEGIN CATCH
    PRINT CONCAT(N'Erreur ', ERROR_NUMBER(), N' : ', ERROR_MESSAGE());
END CATCH;
DECLARE @n int = (SELECT COUNT(*) FROM dbo.Clients_demo);
PRINT CONCAT(N'Lignes dans Clients_demo : ', @n, N'  <- rien n''est passé');

-- Le même message en français (il dépend de la langue de la connexion) :
SET LANGUAGE Français;
BEGIN TRY
    INSERT INTO dbo.Clients_demo (Nom, CodePostal) VALUES (N'Boulangerie du Centre-Ville', '69002');
END TRY
BEGIN CATCH
    PRINT CONCAT(N'Erreur ', ERROR_NUMBER(), N' : ', ERROR_MESSAGE());
END CATCH;
SET LANGUAGE us_english;
--    Le message ne cite que la PREMIÈRE valeur fautive : il peut y en avoir d'autres.

-- 2. TROUVER TOUTES les lignes fautives : comparer LEN() à la taille de chaque colonne.
--    COL_LENGTH donne la taille en OCTETS : nvarchar = 2 octets par caractère, d'où le / 2.
PRINT N'--- 2. Lignes trop longues (taille maximale de la colonne entre crochets)';
DECLARE @maxNom int = COL_LENGTH(N'dbo.Clients_demo', N'Nom') / 2,          -- 30 octets -> 15
        @maxCP  int = COL_LENGTH(N'dbo.Clients_demo', N'CodePostal'),       -- char : 1 octet
        @maxTel int = COL_LENGTH(N'dbo.Clients_demo', N'Telephone');
SELECT Ligne,
       CASE WHEN LEN(Nom)        > @maxNom THEN CONCAT(N'Nom ', LEN(Nom), N' [', @maxNom, N']') ELSE N'' END AS Nom_trop_long,
       CASE WHEN LEN(CodePostal) > @maxCP  THEN CONCAT(N'CP ', LEN(CodePostal), N' [', @maxCP, N']') ELSE N'' END AS CP_trop_long,
       CASE WHEN LEN(Telephone)  > @maxTel THEN CONCAT(N'Tel ', LEN(Telephone), N' [', @maxTel, N']') ELSE N'' END AS Tel_trop_long
FROM dbo.Import_demo
WHERE LEN(Nom) > @maxNom OR LEN(CodePostal) > @maxCP OR LEN(Telephone) > @maxTel
ORDER BY Ligne;
--    LEN ignore les espaces de fin : '06000 ' fait 5, et SQL Server l'accepte dans char(5).

-- 3. LE PIÈGE : une variable ou un CAST trop court coupe SANS AUCUNE ERREUR.
PRINT N'--- 3. Troncature silencieuse (pas d''erreur !)';
DECLARE @nom nvarchar(15) = N'Boulangerie du Centre-Ville';
DECLARE @sansTaille varchar = 'Atelier Nour';        -- varchar sans taille dans DECLARE = varchar(1)
PRINT CONCAT(N'Variable nvarchar(15) : [', @nom, N']');
PRINT CONCAT(N'DECLARE varchar sans taille : [', @sansTaille, N']  <- 1 seul caractère');
PRINT CONCAT(N'CAST(... AS varchar(5)) : [', CAST('0612345678' AS varchar(5)), N']');

-- 4. CORRECTION 1 : la colonne est vraiment trop petite -> l'agrandir (garder NOT NULL !).
PRINT N'--- 4. ALTER COLUMN : Nom passe à nvarchar(60), Telephone à varchar(20)';
ALTER TABLE dbo.Clients_demo ALTER COLUMN Nom       nvarchar(60) NOT NULL;
ALTER TABLE dbo.Clients_demo ALTER COLUMN Telephone varchar(20)  NULL;

-- 5. CORRECTION 2 : la donnée est mal formée -> la nettoyer avant l'INSERT.
--    Téléphone : on enlève espaces, points, tirets ; +33 devient 0. Code postal : 4 chiffres -> zéro devant.
PRINT N'--- 5. Nettoyage puis INSERT';
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.Clients_demo (Nom, CodePostal, Telephone)
    SELECT LTRIM(RTRIM(Nom)),
           RIGHT('00000' + LTRIM(RTRIM(CodePostal)), 5),
           REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(Telephone, ' ', ''), '.', ''), '-', ''), '+33', '0'), '(0)', '')
    FROM dbo.Import_demo ORDER BY Ligne;
    SET @n = @@ROWCOUNT;
    COMMIT;
    PRINT CONCAT(N'Lignes insérées : ', @n);
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Erreur ', ERROR_NUMBER(), N' : ', ERROR_MESSAGE());
END CATCH;
--    Les Id ne commencent pas à 1 : les INSERT ratés ont quand même consommé des numéros IDENTITY (normal).
SELECT Id, Nom, '[' + CodePostal + ']' AS CodePostal, Telephone FROM dbo.Clients_demo ORDER BY Id;

-- 6. CORRECTION 3 (à éviter sauf choix assumé) : couper volontairement avec LEFT et le signaler.
PRINT N'--- 6. LEFT(Nom, 15) : couper exprès, en gardant une trace';
SELECT Ligne, LEFT(Nom, 15) AS Nom_coupe,
       CASE WHEN LEN(Nom) > 15 THEN N'coupé (' + CAST(LEN(Nom) AS nvarchar(5)) + N' car.)' ELSE N'' END AS Note
FROM dbo.Import_demo WHERE LEN(Nom) > 15;

-- Ménage
DROP TABLE dbo.Clients_demo;
DROP TABLE dbo.Import_demo;
PRINT N'--- Fin : tables de démonstration supprimées';
