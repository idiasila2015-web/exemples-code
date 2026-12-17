// FormatException en C# : « Le format de la chaîne d'entrée est incorrect. »
// En anglais (.NET 8 et plus) : « The input string '...' was not in a correct format. »
// Les 4 causes les plus fréquentes, le piège silencieux de la virgule, et les corrections propres
// (TryParse, culture explicite, NumberStyles). Données fictives (un petit bon de commande inventé). Licence MIT.

using System.Globalization;

Console.OutputEncoding = System.Text.Encoding.UTF8;

// On simule un PC réglé en français, pour que le résultat soit le même sur toutes les machines.
// Sur un vrai PC, la culture vient des paramètres régionaux de Windows.
CultureInfo.CurrentCulture = new CultureInfo("fr-FR");
var fr = CultureInfo.CurrentCulture;
var inv = CultureInfo.InvariantCulture;   // culture « neutre » : point décimal, comme en anglais
Console.WriteLine($"Culture du PC : {fr.Name} (séparateur décimal « {fr.NumberFormat.NumberDecimalSeparator} »)");
Console.WriteLine();

// ---------------------------------------------------------------------------
// 1. Les 4 causes classiques (chaque essai est attrapé pour que le programme continue)
// ---------------------------------------------------------------------------
Console.WriteLine("=== 1. Quatre façons de provoquer l'erreur ===");

// Cause A : un champ resté vide (TextBox, cellule, colonne de fichier)
Essayer("A. champ vide", () =>
{
    string quantite = "";                  // l'utilisateur n'a rien tapé
    int n = int.Parse(quantite);
});

// Cause B : un nombre à virgule converti en entier
Essayer("B. décimal dans un int", () =>
{
    string quantite = "2,5";               // int.Parse n'accepte que des chiffres entiers
    int n = int.Parse(quantite);
});

// Cause C : un point décimal sur un PC réglé en français
Essayer("C. point sur un PC français", () =>
{
    string prix = "12.50";                 // venu d'un fichier, d'une API, d'un site en anglais
    decimal p = decimal.Parse(prix);       // le PC attend une virgule : 12,50
});

// Cause D : du texte autour du nombre (unité, symbole monétaire)
Essayer("D. symbole autour du nombre", () =>
{
    string prix = "12,50 €";
    decimal p = decimal.Parse(prix);       // le symbole € n'est pas accepté par défaut
});

// ---------------------------------------------------------------------------
// 2. Le piège silencieux : AUCUNE erreur, mais un résultat faux
// ---------------------------------------------------------------------------
Console.WriteLine();
Console.WriteLine("=== 2. Le piège silencieux ===");
// En culture neutre, la virgule est le séparateur des milliers (1,000 = mille) : elle est ignorée !
double faux = double.Parse("12,50", inv);
Console.WriteLine($"double.Parse(\"12,50\", InvariantCulture) = {faux.ToString(inv)}   <- 1250 au lieu de 12,5, sans erreur !");

// ---------------------------------------------------------------------------
// 3. Les corrections
// ---------------------------------------------------------------------------
Console.WriteLine();
Console.WriteLine("=== 3. Les corrections ===");

// Correction 1 : TryParse ne plante jamais, il renvoie false (pour une saisie de l'utilisateur)
foreach (var saisie in new[] { "", "3", "2,5", "abc" })
{
    if (int.TryParse(saisie, out int qte))
        Console.WriteLine($"1. TryParse     : « {saisie} » -> quantité {qte}");
    else
        Console.WriteLine($"1. TryParse     : « {saisie} » -> refusé, on affiche « Entrez un nombre entier »");
}

// Correction 2 : une culture explicite pour les fichiers et les API (toujours le point)
decimal prixFichier = decimal.Parse("12.50", inv);
Console.WriteLine($"2. Invariant    : « 12.50 » -> {prixFichier} (lu avec InvariantCulture)");

// Correction 3 : la culture française pour ce que tape l'utilisateur
decimal prixSaisi = decimal.Parse("12,50", fr);
Console.WriteLine($"3. fr-FR        : « 12,50 » -> {prixSaisi}");

// Correction 4 : NumberStyles.Currency accepte le symbole € et les espaces des milliers
string montant = "1 234,50 €";                       // espaces normales : .NET les accepte comme séparateur des milliers
if (decimal.TryParse(montant, NumberStyles.Currency, fr, out decimal total))
    Console.WriteLine($"4. Currency     : « 1 234,50 € » -> {total}");

// Correction 5 : Trim() pour l'espace insécable collée depuis Excel ou une page web
// (int.Parse accepte déjà les espaces normales et les retours à la ligne autour du nombre, mais pas celle-ci)
string colle = "42\u00A0";                         // « 42 » suivi d'une espace insécable invisible
Console.WriteLine($"5. Trim         : int.TryParse sans Trim -> {int.TryParse(colle, out _)}, avec Trim -> {int.Parse(colle.Trim())}");

// Bonus : écrire avec InvariantCulture ce qu'on relira avec InvariantCulture (fichier CSV, JSON, base)
decimal tva = 20.5m;
string ecrit = tva.ToString(inv);                 // "20.5" quel que soit le PC
decimal relu = decimal.Parse(ecrit, inv);
Console.WriteLine($"Bonus          : écrit « {ecrit} », relu {relu} -> aller-retour sans erreur");

// ---------------------------------------------------------------------------
static void Essayer(string titre, Action action)
{
    try
    {
        action();
        Console.WriteLine($"{titre} : pas d'erreur");
    }
    catch (FormatException ex)
    {
        Console.WriteLine($"{titre} : FormatException -> {ex.Message}");
    }
}
