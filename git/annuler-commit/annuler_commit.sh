#!/bin/bash
# Git : annuler un commit sans perdre son travail - 6 cas, avec de vraies commandes.
# Tout se passe dans le dossier bac_a_sable : vos propres depots ne sont jamais touches.
cd "$(dirname "$0")" || exit 1
rm -rf bac_a_sable && mkdir bac_a_sable && cd bac_a_sable || exit 1

# Reglages limites a cet exemple (votre configuration Git n'est ni lue ni modifiee).
# Les dates fixes donnent les memes identifiants de commit a chaque lancement.
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 LC_ALL=C GIT_PAGER=cat
export GIT_AUTHOR_NAME=Alex GIT_AUTHOR_EMAIL=alex@exemple.fr
export GIT_COMMITTER_NAME=Alex GIT_COMMITTER_EMAIL=alex@exemple.fr
export GIT_AUTHOR_DATE="2026-01-15T10:00:00+0000" GIT_COMMITTER_DATE="2026-01-15T10:00:00+0000"

lance() {                                      # affiche la commande, puis l'execute
  local ligne="\$" mot
  for mot in "$@"; do
    case "$mot" in *[\ {]*) ligne="$ligne \"$mot\"" ;; *) ligne="$ligne $mot" ;; esac
  done
  echo "$ligne"; "$@" 2>&1
}
titre() { echo; echo "--- $1"; }
depot() {                                      # un depot neuf avec 2 commits
  git init -q -b main "$1" && cd "$1" || exit 1
  echo "Bonjour" > page.txt;  git add page.txt; git commit -q -m "Page d'accueil"
  echo "Contact" >> page.txt; git add page.txt; git commit -q -m "Ajout du contact"
}

# ----------------------------------------------------------------
titre "1. Message rate ou fichier oublie : commit --amend"
depot cas1
echo "body {}" > style.css
lance git add style.css
lance git commit -q --amend -m "Contact et style"
lance git log --oneline
lance git show --name-only --format=%s
cd ..

# ----------------------------------------------------------------
titre "2. Annuler le commit, garder le travail : reset --soft"
depot cas2
lance git reset --soft HEAD~1
lance git log --oneline
lance git status --short
cd ..

# ----------------------------------------------------------------
titre "3. Pareil, mais refaire le git add : reset"
depot cas3
lance git reset HEAD~1
lance git status --short
lance cat page.txt
cd ..

# ----------------------------------------------------------------
titre "4. Tout jeter : reset --hard, et le filet de secours"
depot cas4
lance git reset --hard HEAD~1
lance cat page.txt
lance git reflog
lance git reset --hard "HEAD@{1}"
lance cat page.txt
cd ..

# ----------------------------------------------------------------
titre "5. Commit deja envoye (push) : revert"
git init -q --bare -b main serveur.git
depot cas5
git remote add origin ../serveur.git
git push -q -u origin main
lance git revert --no-edit HEAD
lance git log --oneline
lance cat page.txt
lance git push -q
lance git status -sb
cd ..

# ----------------------------------------------------------------
titre "6. Commit fait sur la mauvaise branche"
depot cas6
lance git branch contact
lance git reset -q --hard HEAD~1
lance git log --oneline main
lance git log --oneline contact
lance git switch contact
cd ..
