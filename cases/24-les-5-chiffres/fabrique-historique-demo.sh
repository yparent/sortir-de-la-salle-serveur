#!/bin/bash
# Fabrique un dépôt de démonstration : l'historique de décembre de Quiche & Clic.
set -e
REPO=${1:-/tmp/quiche-demo}
rm -rf "$REPO"; mkdir -p "$REPO"; cd "$REPO"
git init -q -b main; git config user.email nico@quiche.test; git config user.name Nico
commit(){ echo "$2" >> journal.txt; git add journal.txt; GIT_AUTHOR_DATE="$1" GIT_COMMITTER_DATE="$1" git commit -qm "$2"; }
fusion(){ GIT_AUTHOR_DATE="$2" GIT_COMMITTER_DATE="$2" git merge -q --no-ff "$1" -m "$3"; }
livraison(){ # jour debut milieu fusion message
  b="b$RANDOM"; git checkout -q -b "$b" main
  commit "2026-12-$1T$2:00+01:00" "$5"
  commit "2026-12-$1T$3:00+01:00" "$5 (tests)"
  git checkout -q main; fusion "$b" "2026-12-$1T$4:00+01:00" "Merge: $5"; }
commit "2026-12-01T09:00:00+01:00" "Inventaire du serveur"
livraison 02 20:10 20:50 21:30 "Configs dans Git"
livraison 03 19:30 20:10 20:45 "Script de deploiement idempotent"
livraison 04 20:00 20:40 21:10 "Durcissement SSH"
livraison 07 19:45 20:25 21:20 "Playbook Ansible"
livraison 08 20:05 20:30 21:00 "Secrets chiffres avec sops"
livraison 09 19:50 20:30 21:40 "Image Docker allegee"
livraison 10 20:15 20:40 21:05 "Pipeline CI"
livraison 11 19:40 20:20 20:55 "Serveur decrit en OpenTofu"
livraison 14 20:00 20:40 21:15 "Supervision Prometheus"
livraison 15 19:55 20:20 20:50 "Dashboard du patron"
livraison 16 20:10 20:50 21:35 "Alertes sur le budget d erreur"
livraison 17 09:30 10:15 11:00 "Quiche XXL au catalogue"
b=hot; git checkout -q -b hot main; commit "2026-12-17T11:25:00+01:00" "Prix XXL 24,90 et pas 2,49"
git checkout -q main; fusion hot "2026-12-17T11:38:00+01:00" "fix(prod): prix de la Quiche XXL"
livraison 21 20:00 20:35 21:10 "Caddy devant la boutique"
livraison 22 19:50 20:30 21:05 "ansible-pull toutes les 15 minutes"
livraison 23 20:05 20:40 21:15 "Compte diag-ia en lecture seule"
