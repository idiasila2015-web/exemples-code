# C# : FormatException « Le format de la chaîne d'entrée est incorrect »

En anglais (.NET 8 et plus) : *The input string '…' was not in a correct format.* C'est la même erreur.
Exemple complet et testé (.NET 9, C# 13) : on provoque l'erreur des **4 façons les plus fréquentes**, on montre le
**piège silencieux** de la virgule (12,50 lu 1250 sans erreur), puis on corrige de **5 façons** propres.

| Fichier | Rôle |
|---|---|
| `Program.cs` | le programme commenté (données **fictives** : un petit bon de commande inventé) |
| `FormatExemple.csproj` | le projet .NET 9 (aucun paquet NuGet) |
| `lancer.bat` / `lancer.sh` | lance l'exemple (`dotnet run`) |
| `sortie_attendue.txt` | ce que vous devez obtenir |

## Lancer

Installez le SDK .NET 9 depuis https://dotnet.microsoft.com/download, puis double-cliquez sur `lancer.bat`
(ou, dans ce dossier : `dotnet run`). Le programme se met lui-même en culture `fr-FR` pour donner le même résultat
sur tous les PC.

## Ce que montre l'exemple

Les 4 causes :
1. **A.** un champ resté vide (`int.Parse("")`) ;
2. **B.** un nombre à virgule converti en entier (`int.Parse("2,5")`) ;
3. **C.** un point décimal sur un PC réglé en français (`decimal.Parse("12.50")`) ;
4. **D.** du texte autour du nombre (`decimal.Parse("12,50 €")`).

Le piège : `double.Parse("12,50", CultureInfo.InvariantCulture)` renvoie **1250** sans erreur (la virgule y est le
séparateur des milliers).

Les 5 corrections : `TryParse` pour ce que tape l'utilisateur, `CultureInfo.InvariantCulture` pour les fichiers et
les API, la culture `fr-FR` pour la saisie, `NumberStyles.Currency` pour « 1 234,50 € », `Trim()` pour l'espace
insécable collée depuis Excel. Bonus : écrire avec `ToString(CultureInfo.InvariantCulture)` ce qu'on relira.

Langue du message : avec .NET 5 à 9 le message est en anglais (voir `sortie_attendue.txt`) ; la phrase française
« Le format de la chaîne d'entrée est incorrect. » vient du .NET Framework installé en français.

Code libre (licence MIT).

**Vidéo :** https://youtu.be/yoBNRIqDCGo

**Tutoriel écrit pas à pas (explications, pièges, FAQ) :** https://mondo-facto.blogspot.com/2026/12/c-formatexception-le-format-de-la.html
