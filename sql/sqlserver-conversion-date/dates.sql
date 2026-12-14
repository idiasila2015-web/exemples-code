/* =====================================================================================
   SQL Server : corriger « La conversion d'un type de données varchar en type de données
   datetime a créé une valeur hors limites » (erreur 242) et « Échec de la conversion de la
   date et/ou de l'heure à partir d'une chaîne de caractères » (erreur 241).

   Exemple Mondo Tutos — https://mondo-facto.blogspot.com — données 100 % fictives.
   Testé avec SQL Server 2022 ; TRY_CONVERT demande SQL Server 2012 ou plus récent.
   Le script crée sa propre table (Import_demo) et la supprime à la fin : lancez-le dans
   une base de test (lancer.bat utilise tempdb). Licence MIT.
   ===================================================================================== */
SET NOCOUNT ON;
DECLARE @d datetime;   -- reçoit les conversions qui vont planter

-- 0. Des dates arrivées en TEXTE (import d'un fichier CSV / Excel), comme souvent.
IF OBJECT_ID(N'dbo.Import_demo') IS NOT NULL DROP TABLE dbo.Import_demo;
CREATE TABLE dbo.Import_demo (
    Id        int IDENTITY PRIMARY KEY,
    Client    nvarchar(30),
    DateTexte varchar(20)          -- la date est stockée en texte : c'est là que tout commence
);
INSERT INTO dbo.Import_demo (Client, DateTexte) VALUES
 (N'Atelier Nour',   '05/12/2026'),   -- jj/mm/aaaa (format français)
 (N'Boulangerie Sam','25/12/2026'),   -- jj/mm/aaaa : jour 25 > 12
 (N'Café Yasmine',   '31/02/2026'),   -- 31 février : date impossible
 (N'Dépôt Karim',    'demain'),       -- pas une date du tout
 (N'Épicerie Lina',  '');             -- vide
PRINT N'--- 0. Données importées : 5 lignes, dates en texte jj/mm/aaaa';

-- 1. LE PIÈGE : la même chaîne n'est pas lue pareil selon la langue de la connexion.
--    La langue fixe l'ordre jour/mois (SET DATEFORMAT) : français = dmy, us_english = mdy.
SET LANGUAGE us_english;    -- langue par défaut d'une installation en anglais
PRINT N'--- 1. Langue de la connexion : ' + @@LANGUAGE + N' (ordre mdy)';
BEGIN TRY
    SET @d = CAST('25/12/2026' AS datetime);
END TRY
BEGIN CATCH
    PRINT CONCAT(N'Erreur ', ERROR_NUMBER(), N' : ', ERROR_MESSAGE());
END CATCH;
PRINT CONCAT(N'''05/12/2026'' devient : ', CONVERT(char(10), CAST('05/12/2026' AS datetime), 23),
             N'  <- 12 mai, sans aucune erreur !');

SET LANGUAGE Français;      -- même requête, connexion en français
PRINT N'--- 2. Langue de la connexion : ' + @@LANGUAGE + N' (ordre dmy)';
BEGIN TRY
    SET @d = CAST('2026-12-25' AS datetime);   -- le format « ISO avec tirets » n'est PAS sûr avec datetime
END TRY
BEGIN CATCH
    PRINT CONCAT(N'Erreur ', ERROR_NUMBER(), N' : ', ERROR_MESSAGE());
END CATCH;
PRINT CONCAT(N'''2026-12-05'' en datetime devient : ', CONVERT(char(10), CAST('2026-12-05' AS datetime), 23),
             N'  <- 12 mai aussi !');
BEGIN TRY
    SET @d = CAST('demain' AS datetime);
END TRY
BEGIN CATCH
    PRINT CONCAT(N'Erreur ', ERROR_NUMBER(), N' : ', ERROR_MESSAGE());
END CATCH;

-- 3. CORRECTION 1 : écrire les dates en dur au format AAAAMMJJ (sans tirets) ou AAAA-MM-JJThh:mm:ss.
--    Ces deux formats sont lus pareil quelles que soient la langue et SET DATEFORMAT.
PRINT N'--- 3. Formats sûrs, en français puis en anglais';
SET LANGUAGE Français;
PRINT CONCAT(N'fr : ''20261205'' -> ', CONVERT(char(10), CAST('20261205' AS datetime), 23),
             N' | ''2026-12-05T00:00:00'' -> ', CONVERT(char(10), CAST('2026-12-05T00:00:00' AS datetime), 23));
SET LANGUAGE us_english;
PRINT CONCAT(N'en : ''20261205'' -> ', CONVERT(char(10), CAST('20261205' AS datetime), 23),
             N' | ''2026-12-05T00:00:00'' -> ', CONVERT(char(10), CAST('2026-12-05T00:00:00' AS datetime), 23));
--    Avec les types date et datetime2, 'AAAA-MM-JJ' (avec tirets) est toujours lu année-mois-jour.
SET LANGUAGE Français;
PRINT CONCAT(N'fr : ''2026-12-05'' en date -> ', CONVERT(char(10), CAST('2026-12-05' AS date), 23),
             N' | en datetime2 -> ', CONVERT(char(10), CAST('2026-12-05' AS datetime2), 23));

-- 4. CORRECTION 2 : pour du texte jj/mm/aaaa, dire le format avec CONVERT et le style 103.
--    Le style 103 = jj/mm/aaaa (101 = mm/jj/aaaa, 104 = jj.mm.aaaa, 112 = aaaammjj).
SET LANGUAGE us_english;    -- exprès : même en anglais, le style 103 lit jour/mois
PRINT N'--- 4. CONVERT(date, ..., 103), connexion en ' + @@LANGUAGE;
PRINT CONCAT(N'''25/12/2026'' -> ', CONVERT(char(10), CONVERT(date, '25/12/2026', 103), 23),
             N' | ''05/12/2026'' -> ', CONVERT(char(10), CONVERT(date, '05/12/2026', 103), 23));

-- 5. CORRECTION 3 : avant de convertir une colonne entière, repérer les lignes qui coincent.
--    TRY_CONVERT renvoie NULL au lieu de planter.
--    Attention : une chaîne VIDE ne renvoie pas NULL mais le 1er janvier 1900 !
PRINT N'--- 5. Lignes impossibles à convertir (TRY_CONVERT renvoie NULL)';
PRINT CONCAT(N'Piège : TRY_CONVERT(date, '''', 103) -> ', CONVERT(char(10), TRY_CONVERT(date, '', 103), 23),
             N'  <- une case vide devient le 1er janvier 1900');
SELECT Id, Client, DateTexte
FROM dbo.Import_demo
WHERE TRY_CONVERT(date, NULLIF(LTRIM(RTRIM(DateTexte)), ''), 103) IS NULL   -- NULLIF : vide -> NULL
ORDER BY Id;

-- 6. Ajouter une vraie colonne date, la remplir, et garder la trace des lignes à corriger.
ALTER TABLE dbo.Import_demo ADD DateCommande date NULL;
GO
UPDATE dbo.Import_demo
SET DateCommande = TRY_CONVERT(date, NULLIF(LTRIM(RTRIM(DateTexte)), ''), 103);
PRINT N'--- 6. Colonne DateCommande (type date) remplie';
SELECT Id, Client, DateTexte, DateCommande,
       CASE WHEN DateCommande IS NULL THEN N'à corriger' ELSE N'ok' END AS Etat
FROM dbo.Import_demo
ORDER BY Id;

-- Ménage : l'exemple ne laisse rien derrière lui.
DROP TABLE dbo.Import_demo;
SET LANGUAGE us_english;
PRINT N'--- Fin : table de démonstration supprimée.';
