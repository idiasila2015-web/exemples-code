// Lire et écrire un fichier CSV en C# sans aucune bibliothèque externe.
// TextFieldParser (espace de noms Microsoft.VisualBasic.FileIO) est fourni avec .NET :
// il gère correctement les guillemets, les ; à l'intérieur d'un champ et les "" doublés.
// Données entièrement fictives. Licence MIT.
using System.Globalization;
using System.Text;
using Microsoft.VisualBasic.FileIO;

Console.OutputEncoding = Encoding.UTF8;
var fr = CultureInfo.GetCultureInfo("fr-FR");   // virgule décimale, comme dans un CSV d'Excel français
string dossier = AppContext.BaseDirectory.Contains($"{Path.DirectorySeparatorChar}bin{Path.DirectorySeparatorChar}")
    ? Path.GetFullPath(Path.Combine(AppContext.BaseDirectory, "..", "..", ".."))   // lancé par « dotnet run »
    : Directory.GetCurrentDirectory();
string entree = Path.Combine(dossier, "donnees", "commandes.csv");

// 1. Pourquoi string.Split ne suffit pas : un ; entre guillemets coupe la ligne au mauvais endroit
string ligne4 = File.ReadLines(entree, Encoding.UTF8).ElementAt(4);
Console.WriteLine($"Ligne brute     : {ligne4}");
Console.WriteLine($"Split(';')      : {ligne4.Split(';').Length} morceaux (faux, il en faut 6)");

// 2. Lecture correcte avec TextFieldParser
var commandes = LireCommandes(entree, fr);
Console.WriteLine($"TextFieldParser : {commandes.Count} commandes lues, client n°4 = « {commandes[3].Client} »");
Console.WriteLine();

// 3. Calculs : total par ville
var parVille = commandes
    .GroupBy(c => c.Ville)
    .Select(g => (Ville: g.Key, Nb: g.Count(), Total: g.Sum(c => c.Montant)))
    .OrderByDescending(v => v.Total)
    .ToList();
foreach (var v in parVille)
    Console.WriteLine($"{v.Ville,-8} {v.Nb} commande(s)  {v.Total.ToString("N2", fr),10} €");
decimal total = commandes.Sum(c => c.Montant);
Console.WriteLine($"{"TOTAL",-8} {commandes.Count} commandes    {total.ToString("N2", fr),10} €");

// 4. Écriture d'un CSV que Excel ouvre directement (UTF-8 avec BOM, séparateur ;)
string sortie = Path.Combine(dossier, "resultats", "par_client.csv");
Directory.CreateDirectory(Path.GetDirectoryName(sortie)!);
var lignes = new List<string> { "Client;Ville;Nombre de commandes;Montant total" };
foreach (var g in commandes.GroupBy(c => (c.Client, c.Ville)).OrderBy(g => g.Key.Client, StringComparer.Create(fr, false)))
    lignes.Add(string.Join(";", Champ(g.Key.Client), Champ(g.Key.Ville), g.Count(),
                           g.Sum(c => c.Montant).ToString("0.00", fr)));
File.WriteAllLines(sortie, lignes, new UTF8Encoding(encoderShouldEmitUTF8Identifier: true));
Console.WriteLine();
Console.WriteLine($"Écrit : resultats{Path.DirectorySeparatorChar}par_client.csv ({lignes.Count - 1} clients)");
foreach (var l in lignes) Console.WriteLine("  " + l);

// ---------------------------------------------------------------------------------------------

static List<Commande> LireCommandes(string fichier, CultureInfo culture)
{
    var liste = new List<Commande>();
    using var parser = new TextFieldParser(fichier, Encoding.UTF8);
    parser.TextFieldType = FieldType.Delimited;
    parser.SetDelimiters(";");                 // Excel français enregistre les CSV avec des ;
    parser.HasFieldsEnclosedInQuotes = true;   // "Dupont; Durand" reste UN seul champ
    parser.TrimWhiteSpace = true;
    parser.ReadFields();                       // saute la ligne d'en-tête
    while (!parser.EndOfData)
    {
        string[] f = parser.ReadFields()!;
        liste.Add(new Commande(
            DateOnly.ParseExact(f[0], "dd/MM/yyyy", culture),
            f[1], f[2], f[3],
            int.Parse(f[4], culture),
            decimal.Parse(f[5], NumberStyles.Number, culture)));   // "4,50" -> 4.50
    }
    return liste;
}

// Met un champ entre guillemets s'il contient ; " ou un retour à la ligne (et double les guillemets)
static string Champ(string s) =>
    s.IndexOfAny([';', '"', '\n', '\r']) >= 0 ? "\"" + s.Replace("\"", "\"\"") + "\"" : s;

record Commande(DateOnly Date, string Client, string Ville, string Produit, int Quantite, decimal PrixUnitaire)
{
    public decimal Montant => Quantite * PrixUnitaire;
}
