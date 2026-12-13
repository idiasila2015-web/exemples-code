// NullReferenceException en C# : les 4 causes les plus fréquentes, comment trouver la variable null,
// et les 5 façons propres de corriger (vérifier, ?. , ?? , ??= , initialiser).
// En français, l'erreur s'affiche : « La référence d'objet n'est pas définie à une instance d'un objet. »
// En anglais : « Object reference not set to an instance of an object. »
// Données fictives (une petite bibliothèque de prêt inventée). Licence MIT.

using System.Diagnostics;

Console.OutputEncoding = System.Text.Encoding.UTF8;

// ---------------------------------------------------------------------------
// 1. Les 4 causes classiques (chaque essai est attrapé pour que le programme continue)
// ---------------------------------------------------------------------------
Console.WriteLine("=== 1. Quatre façons de provoquer l'erreur ===");

// Cause A : une variable qui n'a jamais reçu d'objet
Essayer("A. variable jamais remplie", () =>
{
    string? titre = null;              // par exemple : un champ de formulaire resté vide
    Console.WriteLine(titre.Length);   // le compilateur avertit (CS8602), mais compile quand même
});

// Cause B : l'objet existe, mais pas sa liste intérieure
Essayer("B. liste intérieure jamais créée", () =>
{
    var lecteur = new LecteurMalFait { Nom = "Lecteur fictif 1" };
    lecteur.Emprunts.Add("Le Petit Prince");   // Emprunts vaut null : new LecteurMalFait() ne l'a pas créée
});

// Cause C : une recherche qui ne trouve rien renvoie null
Essayer("C. recherche sans résultat", () =>
{
    var livre = Catalogue.FirstOrDefault(l => l.Code == "ZZZ-999");   // aucun livre n'a ce code -> null
    Console.WriteLine(livre.Titre);
});

// Cause D : une case de tableau jamais remplie
Essayer("D. case de tableau vide", () =>
{
    var etageres = new string?[3];     // trois cases, toutes à null au départ
    etageres[0] = "Romans";
    Console.WriteLine(etageres[1].ToUpper());
});

// ---------------------------------------------------------------------------
// 2. Les corrections
// ---------------------------------------------------------------------------
Console.WriteLine();
Console.WriteLine("=== 2. Les corrections ===");

// Correction 1 : vérifier avant d'utiliser (is null / is not null)
var trouve = Catalogue.FirstOrDefault(l => l.Code == "ZZZ-999");
if (trouve is null)
    Console.WriteLine("1. is null      : aucun livre avec le code ZZZ-999");
else
    Console.WriteLine($"1. is null      : {trouve.Titre}");

// Correction 2 : l'opérateur ?. (renvoie null au lieu de planter)
string? titreVide = null;
int? longueur = titreVide?.Length;
Console.WriteLine($"2. ?.           : titreVide?.Length vaut {(longueur is null ? "null" : longueur)} (pas d'erreur)");

// Correction 3 : l'opérateur ?? (une valeur de secours)
string affiche = trouve?.Titre ?? "(titre inconnu)";
Console.WriteLine($"3. ?? secours   : {affiche}");

// Correction 4 : ??= (créer seulement si c'est encore null)
var lecteur2 = new LecteurMalFait { Nom = "Lecteur fictif 2" };
lecteur2.Emprunts ??= new List<string>();
lecteur2.Emprunts.Add("Le Petit Prince");
Console.WriteLine($"4. ??=          : {lecteur2.Nom} a {lecteur2.Emprunts.Count} emprunt(s)");

// Correction 5 : la vraie solution, initialiser à la création (= new())
var lecteur3 = new LecteurBienFait { Nom = "Lecteur fictif 3" };
lecteur3.Emprunts.Add("Vingt mille lieues sous les mers");
lecteur3.Emprunts.Add("Le Comte de Monte-Cristo");
Console.WriteLine($"5. = new()      : {lecteur3.Nom} a {lecteur3.Emprunts.Count} emprunt(s)");

// Bonus : refuser un null dès l'entrée d'une méthode, avec un message clair
Console.WriteLine();
Console.WriteLine("=== 3. Bonus : un message clair au lieu de NullReferenceException ===");
try
{
    Enregistrer(null);
}
catch (ArgumentNullException e)
{
    Console.WriteLine($"ArgumentNullException, paramètre « {e.ParamName} » : on sait tout de suite QUOI est null");
}

// ---------------------------------------------------------------------------
// Fonctions et données
// ---------------------------------------------------------------------------

// Exécute un essai et affiche l'erreur, avec la méthode et la ligne qui l'ont provoquée.
static void Essayer(string nom, Action essai)
{
    try
    {
        essai();
        Console.WriteLine($"{nom} : pas d'erreur");
    }
    catch (NullReferenceException e)
    {
        // La ligne fautive est dans la pile d'appels (StackTrace). On n'affiche que le numéro de ligne,
        // pas le chemin complet du fichier sur le disque.
        var cadre = new StackTrace(e, true).GetFrame(0);
        int ligne = cadre?.GetFileLineNumber() ?? 0;
        Console.WriteLine($"{nom} : NullReferenceException à la ligne {ligne} de Program.cs");
        if (nom.StartsWith("A."))
            Console.WriteLine($"   message de .NET : {e.Message}");   // la langue dépend de la version de .NET (voir README)
    }
}

static void Enregistrer(string? titre)
{
    ArgumentNullException.ThrowIfNull(titre);   // .NET 6 et plus
    Console.WriteLine($"Enregistré : {titre}");
}

partial class Program
{
    // Catalogue fictif
    static readonly List<Livre> Catalogue =
    [
        new("ROM-001", "Le Petit Prince"),
        new("ROM-002", "Vingt mille lieues sous les mers"),
        new("ROM-003", "Le Comte de Monte-Cristo"),
    ];
}

record Livre(string Code, string Titre);

// Mauvais : la liste n'est jamais créée, elle vaut null tant qu'on ne fait rien.
class LecteurMalFait
{
    public string Nom { get; set; } = "";
    public List<string>? Emprunts { get; set; }
}

// Bon : la liste est créée en même temps que l'objet.
class LecteurBienFait
{
    public string Nom { get; set; } = "";
    public List<string> Emprunts { get; set; } = new();
}
