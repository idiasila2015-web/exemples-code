# Exemples de code — Mondo Facto

Exemples **complets, testés et commentés** qui accompagnent les tutoriels vidéo de la chaîne YouTube **Mondo Tutos**
et les articles du blog **Mondo Facto** (https://mondo-facto.blogspot.com).

Chaque dossier contient le code, les données d'exemple (toujours fictives), un `README.md` et la sortie attendue.

| Langage | Exemple | Ce qu'on apprend |
|---|---|---|
| Java | [jena-ontologie-sparql](java/jena-ontologie-sparql) | Apache Jena : charger une ontologie OWL, requêtes SPARQL, raisonneur — [vidéo](https://youtu.be/m4aQhf1eE98) |
| C# | [csv-textfieldparser](csharp/csv-textfieldparser) | Lire et écrire un CSV (séparateur ;, guillemets, virgule décimale) avec TextFieldParser, sans bibliothèque ; pourquoi Split ne suffit pas — [vidéo](https://youtu.be/aijjeaHCO04) |
| Python | [excel-pandas-openpyxl](python/excel-pandas-openpyxl) | Lire et écrire un fichier Excel : pandas (read_excel, groupby, plusieurs feuilles) + openpyxl (mise en forme, formule) — [vidéo](https://youtu.be/GiZULF5Dvhs) |
| PowerShell | [renommer-fichiers-en-masse](powershell/renommer-fichiers-en-masse) | Renommer des fichiers en masse avec Rename-Item : aperçu, espaces, extension, date devant le nom, numérotation, -LiteralPath, annulation par journal CSV — [vidéo](https://youtu.be/fIueVj3dob4) |
| SQL Server | [sqlserver-supprimer-doublons](sql/sqlserver-supprimer-doublons) | Supprimer les doublons en gardant une ligne : GROUP BY/HAVING, ROW_NUMBER + CTE, aperçu, transaction contrôlée, index UNIQUE, lignes identiques sans clé — [vidéo](https://youtu.be/k82Jrzd06jI) |
| Java | [comparer-chaines-equals](java/comparer-chaines-equals) | Comparer deux chaînes : `==` ou `equals` ? Majuscules, `null`, espaces, tri avec accents (Collator), piège des Integer — [vidéo](https://youtu.be/Zk1izlUQwms) |
| Python | [unicodedecodeerror-csv](python/unicodedecodeerror-csv) | Corriger « UnicodeDecodeError » en lisant un CSV : cp1252, utf-8-sig, BOM invisible, fausses solutions, écrire pour Excel — [vidéo](https://youtu.be/PWp5vsFYYn8) |
| Python | [modulenotfounderror-pip](python/modulenotfounderror-pip) | Corriger « ModuleNotFoundError: No module named » et « 'pip' n'est pas reconnu » : quel Python, py -m pip, sys.path, pillow → PIL, fichier csv.py — [vidéo](https://youtu.be/6jdHadavbBI) |
| PowerShell | [execution-scripts-desactivee](powershell/execution-scripts-desactivee) | Corriger « l'exécution de scripts est désactivée sur ce système » (npm, tsc, Activate.ps1) : Get-ExecutionPolicy -List, RemoteSigned pour son compte, Unblock-File, Bypass le temps d'un lancement — [vidéo](https://youtu.be/BGHe1rjMVHg) |
| C# | [nullreferenceexception](csharp/nullreferenceexception) | Corriger « NullReferenceException : la référence d'objet n'est pas définie à une instance d'un objet » : 4 causes (variable, liste intérieure, FirstOrDefault, tableau), ligne fautive, avertissement CS8602, `is null`, `?.`, `??`, `??=`, `= new()`, ThrowIfNull — [vidéo](https://youtu.be/kpv7VeQ7ATQ) |
| SQL Server | [sqlserver-conversion-date](sql/sqlserver-conversion-date) | Corriger « La conversion d'un type de données varchar en type de données datetime a créé une valeur hors limites » (erreur 242) et l'erreur 241 : langue de la connexion / SET DATEFORMAT, format AAAAMMJJ, CONVERT style 103, TRY_CONVERT, piège de la chaîne vide (1900-01-01) — [vidéo](https://youtu.be/g_ZR1ju7S6Q) |
| Java | [exception-in-thread-main](java/exception-in-thread-main) | Comprendre et corriger « Exception in thread "main" » : lire la trace (quoi, où, pourquoi), NullPointerException, ArrayIndexOutOfBoundsException sur args[0], NumberFormatException, / by zero, Caused by, « impossible de charger la classe principale » — [vidéo](https://youtu.be/GJTalEQlBMs) |
| C# | [formatexception](csharp/formatexception) | Corriger « FormatException : le format de la chaîne d'entrée est incorrect » (Input string was not in a correct format) : champ vide, décimal dans un int, point ou virgule selon la culture, symbole €, piège 12,50 → 1250, TryParse, InvariantCulture, NumberStyles.Currency, Trim — [vidéo](https://youtu.be/yoBNRIqDCGo) |
| SQL Server | [sqlserver-donnees-tronquees](sql/sqlserver-donnees-tronquees) | Corriger « Les données de chaîne ou binaires seraient tronquées » (String or binary data would be truncated, erreurs 2628 et 8152) : trouver toutes les lignes trop longues (LEN, COL_LENGTH en octets), troncature silencieuse des variables et de `varchar` sans taille, ALTER COLUMN, nettoyage, LEFT assumé — [vidéo](https://youtu.be/HaGKczIhXtQ) |
| PowerShell | [commande-non-reconnue](powershell/commande-non-reconnue) | Corriger « Le terme … n'est pas reconnu comme nom d'applet de commande, fonction, fichier de script ou programme exécutable » (CommandNotFoundException) : faute de frappe, script sans `.\`, chemin avec espaces, fonction d'un autre script (dot-sourcing), module non chargé, programme absent du PATH — [vidéo](https://youtu.be/-hftKLq1H6s) |
| Python | [nonetype-not-subscriptable](python/nonetype-not-subscriptable) | Corriger « TypeError: 'NoneType' object is not subscriptable » : lire la ligne soulignée (^), return oublié, `liste = liste.sort()`, `dict.get()` sans valeur par défaut, `re.match()` qui ne trouve rien, recherche vide (find()), les erreurs cousines (`has no attribute`, `is not iterable`) — [vidéo](https://youtu.be/6j9egx52Pqo) |
| Java | [scanner-nextline-saute](java/scanner-nextline-saute) | Corriger le Scanner qui « saute » le `nextLine()` après `nextInt()` : la touche Entrée restée dans le tampon, `nextLine()` en plus ou tout en `nextLine()` + `Integer.parseInt`, `InputMismatchException` et boucle infinie, `nextDouble()` et la virgule (useLocale), un seul Scanner (`No line found`) — [vidéo](https://youtu.be/TQg7PM1K1Ic) |

**Télécharger :** bouton vert « Code » → « Download ZIP », ou `git clone`.

Licence MIT : réutilisez librement, y compris dans vos projets et mémoires.
