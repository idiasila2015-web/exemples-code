# Git : annuler un commit sans perdre son travail

Six situations courantes, avec de vraies commandes exécutées dans un dossier jetable (`bac_a_sable`).
Vos propres dépôts et votre configuration Git ne sont jamais touchés.

| Fichier | Rôle |
|---|---|
| `annuler_commit.sh` | le script commenté (6 cas) |
| `lancer.bat` / `lancer.sh` | lance l'exemple (Windows / Linux-macOS) |
| `sortie_attendue.txt` | ce que vous devez obtenir (mêmes identifiants de commit, car les dates sont fixes) |

## Lancer

- **Windows** : double-cliquez sur `lancer.bat` (Git pour Windows doit être installé : https://git-scm.com).
- **Linux / macOS** : `sh lancer.sh` (Git 2.28 ou plus récent)

## Quelle commande choisir ?

| Situation | Commande |
|---|---|
| 1. Message raté ou fichier oublié | `git commit --amend` |
| 2. Annuler le commit, garder les fichiers prêts à être commités | `git reset --soft HEAD~1` |
| 3. Annuler le commit, garder les fichiers, refaire le `git add` | `git reset HEAD~1` |
| 4. Tout jeter (**les modifications non commitées sont perdues**) | `git reset --hard HEAD~1` |
| 5. Le commit est déjà envoyé (`push`) | `git revert HEAD` |
| 6. Commit fait sur la mauvaise branche | `git branch contact`, `git reset --hard HEAD~1`, `git switch contact` |

Un commit effacé par erreur se retrouve avec `git reflog`, puis `git reset --hard "HEAD@{1}"`.

**Vidéo :** https://youtu.be/0CpH4kDvSNE

Données fictives. Code libre (licence MIT). Blog : https://mondo-facto.blogspot.com
