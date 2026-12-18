# PowerShell : « l'exécution de scripts est désactivée sur ce système » — comprendre et corriger

Le message complet sous Windows en français :

> Impossible de charger le fichier C:\...\script.ps1, car l'exécution de scripts est désactivée sur ce système.
> (FullyQualifiedErrorId : UnauthorizedAccess)

Il arrive aussi avec `npm`, `tsc`, `ng`, `yarn` ou l'activation d'un environnement Python (`Activate.ps1`) :
ces commandes sont des scripts `.ps1`. Ce n'est **pas un bug** : c'est la **stratégie d'exécution** de PowerShell,
réglée par défaut sur `Restricted` sur Windows 10 et 11 (aucun script autorisé).

Exemple complet et testé (Windows PowerShell 5.1, Windows 11). **Il ne change pas la stratégie de votre PC** :
chaque essai tourne dans un PowerShell enfant (portée `Process`, effacée à sa fermeture).

| Fichier | Rôle |
|---|---|
| `verifier.ps1` | le script commenté (UTF-8 avec BOM) : 6 essais Restricted / RemoteSigned / Unblock-File / Bypass |
| `lancer.bat` | le lance sous Windows (double-clic) |
| `sortie_attendue.txt` | ce que vous devez obtenir (la partie 1 dépend de votre PC) |

## Lancer

Double-cliquez sur `lancer.bat`, ou dans une console :

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File verifier.ps1
```

## Les 3 corrections, de la plus prudente à la plus large

1. **Une seule fois** : `powershell -ExecutionPolicy Bypass -File script.ps1` — rien n'est changé sur le PC.
2. **Script téléchargé dont vous êtes sûr** : `Unblock-File .\script.ps1` (retire la marque « venu d'Internet »).
3. **Durable, pour votre compte seulement, sans droits administrateur** :

```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

`RemoteSigned` = vos scripts locaux passent ; ceux qui viennent d'Internet doivent être signés ou débloqués.
C'est la valeur par défaut de Windows Server.

## Pièges

- **Unrestricted ou Bypass pour toute la machine** : déconseillé, n'importe quel script téléchargé pourrait s'exécuter.
- **PC d'entreprise** : si `Get-ExecutionPolicy -List` montre `MachinePolicy` ou `UserPolicy`, c'est une stratégie de groupe :
  elle gagne toujours. Voyez avec votre service informatique, ne la contournez pas.
- **Fichier ZIP téléchargé** : les fichiers extraits gardent la marque Internet ; `Unblock-File` sur le ZIP avant d'extraire,
  ou sur les `.ps1` après (`Get-ChildItem *.ps1 | Unblock-File`).
- **Ce n'est pas une protection antivirus** : la stratégie d'exécution évite les lancements par erreur, elle n'arrête pas
  quelqu'un qui veut vraiment lancer un script (Microsoft le dit lui-même).
- **Linux / macOS** : PowerShell 7 n'y applique pas de stratégie d'exécution ; l'exemple est donc pour Windows.

Documentation officielle : https://learn.microsoft.com/fr-fr/powershell/module/microsoft.powershell.core/about/about_execution_policies
et https://learn.microsoft.com/fr-fr/powershell/module/microsoft.powershell.security/set-executionpolicy

Données fictives. Code libre (licence MIT).

**Vidéo :** https://youtu.be/BGHe1rjMVHg

**Tutoriel écrit pas à pas (explications, pièges, FAQ) :** https://mondo-facto.blogspot.com/2026/12/powershell-lexecution-de-scripts-est.html
