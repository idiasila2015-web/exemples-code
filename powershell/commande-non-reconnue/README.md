# PowerShell : « Le terme … n'est pas reconnu comme nom d'applet de commande » — les 6 causes et leur correction

Le message complet sous Windows PowerShell 5.1 en français :

> Le terme « xxx » n'est pas reconnu comme nom d'applet de commande, fonction, fichier de script ou programme exécutable.
> Vérifiez l'orthographe du nom, ou si un chemin d'accès existe, vérifiez que le chemin d'accès est correct et réessayez.
> (CommandNotFoundException)

En anglais (PowerShell 7) : *The term 'xxx' is not recognized as a name of a cmdlet, function, script file, or executable program.*
PowerShell ne trouve **aucune** commande portant ce nom. L'exemple reproduit les 6 causes les plus fréquentes, puis les corrige.

| Fichier | Rôle |
|---|---|
| `verifier.ps1` | le script commenté (UTF-8 avec BOM) : 6 cas, chacun « erreur puis correction » |
| `lancer.bat` | le lance sous Windows (double-clic) |
| `sortie_attendue.txt` | ce que vous devez obtenir |

**Il ne modifie rien sur votre PC** : les fichiers de test sont créés dans `bac_a_sable\`, et le PATH n'est changé que
pour la fenêtre PowerShell du test.

## Lancer

Double-cliquez sur `lancer.bat`, ou dans une console :

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File verifier.ps1
```

## Les 6 causes

| # | Cause | Correction |
|---|---|---|
| 1 | Faute de frappe (`Get-ChildItme`) | `Get-Command *ChildItem*`, touche **Tab** pour compléter |
| 2 | Script du dossier courant tapé sans `.\` (`bonjour.ps1`) | `.\bonjour.ps1` : PowerShell ne cherche jamais dans le dossier courant |
| 3 | Chemin avec espaces sans guillemets (`.\Mon dossier\rapport.ps1` → « .\Mon ») | `& '.\Mon dossier\rapport.ps1'` |
| 4 | Fonction définie dans un autre script, ou appelée avant sa définition | dot-sourcing `. .\outils.ps1` ; définir la fonction en haut du script |
| 5 | Commande d'un module non chargé | `Import-Module` (ou module placé dans un dossier de `$env:PSModulePath`) |
| 6 | Programme installé mais absent du PATH (node, git, python, code…) | fermer/rouvrir PowerShell, ou recharger le PATH ; sinon ajouter son dossier au PATH |

Recharger le PATH enregistré sans fermer la fenêtre :

```powershell
$env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')
```

## Pièges

- **Guillemets sans `&`** : `'.\Mon dossier\rapport.ps1'` tout seul affiche le texte, il ne lance rien.
- **Commande d'un autre système** : `ls -la`, `grep`, `sudo` ou `apt` viennent de Linux ; `Get-ADUser` demande le module
  ActiveDirectory (outils RSAT). Vérifiez d'abord que la commande existe sous Windows et d'où elle vient.
- **« pip / python / node n'est pas reconnu »** juste après l'installation : la console était ouverte avant ; rouvrez-la.
  Si ça persiste, l'option « Add to PATH » de l'installateur n'était pas cochée.
- **Modifier le PATH durablement** : passez par Paramètres → Système → Informations système → « Paramètres avancés du système » →
  Variables d'environnement, et ajoutez une ligne à **Path** (n'écrasez jamais la valeur existante).

Documentation officielle :
https://learn.microsoft.com/fr-fr/powershell/module/microsoft.powershell.core/about/about_command_precedence ,
https://learn.microsoft.com/fr-fr/powershell/module/microsoft.powershell.core/about/about_scripts ,
https://learn.microsoft.com/fr-fr/powershell/module/microsoft.powershell.core/about/about_environment_variables

Données fictives. Code libre (licence MIT).

**Vidéo :** https://youtu.be/-hftKLq1H6s
