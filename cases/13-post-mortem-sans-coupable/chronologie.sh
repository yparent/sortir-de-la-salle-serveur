#!/usr/bin/env bash
# Case 13 : rassemble les logs d'une fenêtre de temps pour écrire la chronologie d'un incident.
# Lecture seule : le script ne modifie rien.
#
# Usage : sudo bash chronologie.sh "2026-12-12 08:30" "2026-12-12 10:30" > chronologie.md
#
# Variable :
#   SERVICE  unité systemd de l'application, défaut quiche-app
set -euo pipefail

if [[ $# -ne 2 ]]; then
  echo "Usage : $0 \"AAAA-MM-JJ HH:MM\" \"AAAA-MM-JJ HH:MM\"" >&2
  exit 1
fi

DEBUT="$1"
FIN="$2"
SERVICE="${SERVICE:-quiche-app}"

if ! command -v journalctl >/dev/null 2>&1; then
  echo "journalctl introuvable : ce script vise une machine avec systemd." >&2
  exit 1
fi

section() {
  printf '\n## %s\n\n```\n' "$1"
}

fin_section() {
  printf '```\n'
}

journal() {
  # Ne pas arrêter le script si une source est vide ou inaccessible.
  journalctl --no-pager -o short-iso --since "$DEBUT" --until "$FIN" "$@" 2>&1 \
    || echo "(aucune entrée ou accès refusé)"
}

printf '# Chronologie brute du %s au %s\n\n' "$DEBUT" "$FIN"
printf 'Générée le %s sur %s. Ce sont des faits bruts : à trier, puis compléter avec les témoins.\n' \
  "$(date '+%F %H:%M')" "$(hostname)"

section "Application ($SERVICE)"
journal -u "$SERVICE"
fin_section

section "Tâches planifiées (cron)"
journal -t CRON -t cron
fin_section

section "Noyau (disque, mémoire, matériel)"
journal -k
fin_section

section "Erreurs et avertissements, tous services confondus"
journal -p warning
fin_section

section "Espace disque maintenant"
df -h -x tmpfs -x devtmpfs 2>&1 || true
fin_section

section "Plus gros dossiers sous / (maintenant)"
du -xh --max-depth=2 / 2>/dev/null | sort -rh | head -n 15 || true
fin_section

section "Connexions SSH pendant la fenêtre"
journal -u ssh -u sshd
fin_section
