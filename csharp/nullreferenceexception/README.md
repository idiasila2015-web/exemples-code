# C# : NullReferenceException « La référence d'objet n'est pas définie à une instance d'un objet »

En anglais : *Object reference not set to an instance of an object.* C'est la même erreur.
Exemple complet et testé (.NET 9, C# 13) : on provoque l'erreur des **4 façons les plus fréquentes**,
on affiche la **ligne fautive**, puis on la corrige de **5 façons** propres.

| Fichier | Rôle |
|---|---|
| `Program.cs` | le programme commenté (données **fictives** : une petite bibliothèque de prêt inventée) |
| `NullRefExemple.csproj` | le projet .NET 9 (aucun paquet NuGet, `<Nullable>enable</Nullable>`) |
| `lancer.bat` / `lancer.sh` | lance l'exemple (`dotnet run`) |
| `sortie_attendue.txt` | ce que vous devez obtenir |

## Lancer

Installez le SDK .NET 9 depuis https://dotnet.microsoft.com/download, puis double-cliquez sur `lancer.bat`
(ou, dans ce dossier : `dotnet run`).

## Ce que montre l'exemple

Les 4 causes :
1. **A.** une variable qui n'a jamais reçu d'objet (`string? titre = null; titre.Length`) ;
2. **B.** un objet créé, mais pas sa liste intérieure (`new Lecteur()` ne crée pas `Emprunts`) ;
3. **C.** une recherche qui ne trouve rien (`FirstOrDefault` renvoie `null`) ;
4. **D.** une case de tableau jamais remplie (`new string?[3]`).

Les 5 corrections : `is null`, `?.`, `??`, `??=`, et surtout **initialiser à la création** (`= new()`).
Bonus : `ArgumentNullException.ThrowIfNull` pour obtenir un message qui dit **quel** paramètre est null.

À la compilation, le projet affiche 4 avertissements **CS8602** (« Déréférencement d'une éventuelle référence null ») :
ce sont exactement les 4 lignes qui plantent (20, 27, 34 et 42). C'est voulu : lisez ces avertissements, ils annoncent
l'erreur avant l'exécution.

Langue du message : avec .NET 5 à 9, le message de l'exception est en anglais (voir `sortie_attendue.txt`) ; la
version française vient du .NET Framework installé en français.

Code libre (licence MIT).

**Vidéo :** https://youtu.be/kpv7VeQ7ATQ

**Tutoriel écrit pas à pas (explications, pièges, FAQ) :** https://mondo-facto.blogspot.com/2026/12/c-nullreferenceexception-la-reference.html
