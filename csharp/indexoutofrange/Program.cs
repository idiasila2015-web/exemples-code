// IndexOutOfRangeException en C# : « L'index se trouve en dehors des limites du tableau. »
// En anglais : « Index was outside the bounds of the array. »
// Et sa cousine des listes : ArgumentOutOfRangeException « Index was out of range. Must be non-negative and less
// than the size of the collection. »
// Les 4 causes les plus fréquentes, puis les corrections propres. Données fictives (notes d'élèves inventées). Licence MIT.

Console.OutputEncoding = System.Text.Encoding.UTF8;

int[] notes = { 12, 15, 9, 17 };          // 4 cases : indices 0, 1, 2 et 3
Console.WriteLine($"notes.Length = {notes.Length} -> indices valides : 0 à {notes.Length - 1}");
Console.WriteLine();

// ---------------------------------------------------------------------------
// 1. Les 4 causes classiques (chaque essai est attrapé pour que le programme continue)
// ---------------------------------------------------------------------------
Console.WriteLine("=== 1. Quatre façons de provoquer l'erreur ===");

// Cause A : la boucle va une case trop loin (<= au lieu de <)
Essayer("A. boucle i <= Length", () =>
{
    int total = 0;
    for (int i = 0; i <= notes.Length; i++)   // i vaut 4 au dernier tour : la case 4 n'existe pas
        total += notes[i];
});

// Cause B : compter à partir de 1 (la « dernière case » n'est pas notes[Length])
Essayer("B. dernière case = notes[Length]", () =>
{
    int derniere = notes[notes.Length];        // la dernière case est notes[Length - 1]
});

// Cause C : une ligne de fichier qui a moins de colonnes que prévu
Essayer("C. Split avec une colonne manquante", () =>
{
    string ligne = "Durand;Lina";              // la 3e colonne (la note) est absente
    string[] parts = ligne.Split(';');         // parts.Length vaut 2
    string note = parts[2];
});

// Cause D : une List<T> vide ou trop courte (exception différente, même idée)
Essayer("D. List vide", () =>
{
    var inscrits = new List<string>();         // aucun élément
    string premier = inscrits[0];
});

// ---------------------------------------------------------------------------
// 2. Les corrections
// ---------------------------------------------------------------------------
Console.WriteLine();
Console.WriteLine("=== 2. Les corrections ===");

// Correction 1 : < Length (et jamais <=)
int somme = 0;
for (int i = 0; i < notes.Length; i++)
    somme += notes[i];
Console.WriteLine($"1. for (i < Length)        : somme = {somme}");

// Correction 2 : foreach, aucun indice à gérer
int somme2 = 0;
foreach (int n in notes)
    somme2 += n;
Console.WriteLine($"2. foreach                 : somme = {somme2}");

// Correction 3 : la dernière case avec Length - 1, ou ^1 (index depuis la fin, C# 8+)
Console.WriteLine($"3. dernière case           : notes[Length - 1] = {notes[notes.Length - 1]}, notes[^1] = {notes[^1]}");

// Correction 4 : vérifier le nombre de colonnes AVANT de lire
string[] lignes = { "Martin;Yanis;14", "Durand;Lina", "Petit;Sami;11" };
foreach (string l in lignes)
{
    string[] p = l.Split(';');
    if (p.Length < 3)
    {
        Console.WriteLine($"4. ligne ignorée (colonnes : {p.Length}/3) : « {l} »");
        continue;
    }
    Console.WriteLine($"4. {p[1]} {p[0]} : {p[2]}");
}

// Correction 5 : tester Count (ou utiliser FirstOrDefault / ElementAtOrDefault)
var vides = new List<string>();
string premier = vides.Count > 0 ? vides[0] : "(liste vide)";
Console.WriteLine($"5. Count > 0 ?             : {premier}");
Console.WriteLine($"5. FirstOrDefault()        : {vides.FirstOrDefault() ?? "(null)"}");
Console.WriteLine($"5. ElementAtOrDefault(7)   : {notes.ElementAtOrDefault(7)}   <- 0 par défaut pour un int, pas d'erreur");

// ---------------------------------------------------------------------------
// Outil : lance un essai et affiche l'exception au lieu de planter
// ---------------------------------------------------------------------------
static void Essayer(string titre, Action essai)
{
    try
    {
        essai();
        Console.WriteLine($"{titre} : pas d'erreur");
    }
    catch (Exception ex)
    {
        Console.WriteLine($"{titre} : {ex.GetType().Name}");
        Console.WriteLine($"   -> {ex.Message}");
    }
}
