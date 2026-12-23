# C# : IndexOutOfRangeException « L'index se trouve en dehors des limites du tableau »

En anglais : *Index was outside the bounds of the array.* Pour une `List<T>`, c'est sa cousine
`ArgumentOutOfRangeException` : *Index was out of range. Must be non-negative and less than the size of the collection.*
Exemple complet et testé (.NET 9, C# 13) : on provoque l'erreur des **4 façons les plus fréquentes**, puis on corrige
de **5 façons** propres.

| Fichier | Rôle |
|---|---|
| `Program.cs` | le programme commenté (données **fictives** : des notes d'élèves inventées) |
| `IndexExemple.csproj` | le projet .NET 9 (aucun paquet NuGet) |
| `lancer.bat` / `lancer.sh` | lance l'exemple (`dotnet run`) |
| `sortie_attendue.txt` | ce que vous devez obtenir |

## Lancer

Installez le SDK .NET 9 depuis https://dotnet.microsoft.com/download, puis double-cliquez sur `lancer.bat`
(ou, dans ce dossier : `dotnet run`).

## Ce que montre l'exemple

Les 4 causes :
1. **A.** une boucle `for (i = 0; i <= tab.Length; i++)` qui va une case trop loin ;
2. **B.** la « dernière case » lue avec `tab[tab.Length]` (les indices commencent à 0) ;
3. **C.** une ligne de fichier découpée avec `Split` qui a moins de colonnes que prévu ;
4. **D.** une `List<T>` vide lue avec `liste[0]` (→ `ArgumentOutOfRangeException`).

Les 5 corrections : `i < Length`, `foreach`, `tab[Length - 1]` ou `tab[^1]` (C# 8+), vérifier `parts.Length` avant de
lire une colonne, tester `Count` ou utiliser `FirstOrDefault()` / `ElementAtOrDefault()`.

Langue du message : avec .NET 5 à 9 le message est en anglais (voir `sortie_attendue.txt`) ; la phrase française
« L'index se trouve en dehors des limites du tableau. » vient du .NET Framework installé en français.

Code libre (licence MIT).

**Vidéo :** https://youtu.be/QblLCYs47xc
