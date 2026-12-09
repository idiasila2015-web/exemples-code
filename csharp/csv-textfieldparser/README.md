# C# : lire et écrire un fichier CSV avec TextFieldParser (sans bibliothèque)

Exemple complet et testé (.NET 9, C# 13) : on lit un CSV enregistré par Excel en français (séparateur `;`,
virgule décimale, UTF-8), y compris des champs **entre guillemets** qui contiennent un `;` ou des `""`,
on calcule des totaux, puis on écrit un nouveau CSV qu'Excel ouvre directement.

| Fichier | Rôle |
|---|---|
| `donnees/commandes.csv` | 8 commandes **fictives** d'une papeterie inventée |
| `Program.cs` | le programme commenté |
| `CsvExemple.csproj` | le projet .NET 9 (aucun paquet NuGet) |
| `lancer.bat` / `lancer.sh` | lance l'exemple (`dotnet run`) |
| `sortie_attendue.txt` | ce que vous devez obtenir |

## Lancer

Installez le SDK .NET 9 depuis https://dotnet.microsoft.com/download, puis double-cliquez sur `lancer.bat`
(ou, dans ce dossier : `dotnet run`). Résultat : `resultats/par_client.csv`.

## Ce que montre l'exemple

1. Pourquoi `ligne.Split(';')` donne un résultat faux dès qu'un champ contient `;` entre guillemets.
2. `TextFieldParser` (espace de noms `Microsoft.VisualBasic.FileIO`, fourni avec .NET) :
   `SetDelimiters(";")`, `HasFieldsEnclosedInQuotes = true`, `ReadFields()` ligne par ligne.
3. Conversion des nombres et des dates avec la culture `fr-FR` (`"4,50"` → `4.50m`, `dd/MM/yyyy`).
4. LINQ `GroupBy` / `Sum` pour les totaux par ville et par client.
5. Écriture d'un CSV propre : guillemets ajoutés seulement quand il le faut, `""` doublés, UTF-8 **avec BOM**
   pour que Excel affiche correctement les accents.

Pièges courants : accents illisibles dans Excel (CSV écrit sans BOM), `FormatException` sur `"4,50"`
(culture anglaise par défaut sur certains PC/serveurs), et colonnes décalées avec `Split`.

Données fictives. Code libre (licence MIT). **Tutoriel écrit pas à pas (explications, pièges, FAQ) :** https://mondo-facto.blogspot.com/2026/12/c-lire-et-ecrire-un-fichier-csv-sans.html

**Vidéo :** https://youtu.be/aijjeaHCO04
