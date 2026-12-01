#!/usr/bin/env bash
# Case 01 · Collecte en lecture seule de ce qui tourne sur ce serveur.
# Ne modifie rien. Écrit un fichier texte dans le dossier courant.
# Usage : sudo bash inventaire.sh

set -uo pipefail

HOST="$(hostname)"
OUT="inventaire-brut-${HOST}-$(date +%F).txt"

section() {
  printf '\n===== %s =====\n' "$1"
}

run() {
  # Lance une commande, affiche un message clair si elle échoue ou n'existe pas.
  if command -v "$1" >/dev/null 2>&1; then
    "$@" 2>&1 || echo "(la commande '$*' a renvoyé une erreur)"
  else
    echo "(commande '$1' absente sur ce système)"
  fi
}

{
  echo "Inventaire brut de ${HOST}, généré le $(date '+%F %T')"

  section "Système"
  cat /etc/os-release 2>/dev/null | grep -E '^(PRETTY_NAME|VERSION_ID)='
  run uname -r
  run uptime

  section "Ports ouverts et processus"
  run ss -tulpn

  section "Services actifs"
  run systemctl list-units --type=service --state=running --no-pager

  section "Timers systemd"
  run systemctl list-timers --all --no-pager

  section "Crontab de root"
  crontab -l -u root 2>/dev/null || echo "(aucune)"

  section "Crontabs des utilisateurs"
  for user_tab in /var/spool/cron/crontabs/*; do
    [ -e "$user_tab" ] || { echo "(aucune)"; break; }
    echo "--- $(basename "$user_tab")"
    cat "$user_tab"
  done

  section "Fichiers dans /etc/cron.d et cron.*"
  ls -la /etc/cron.d /etc/cron.daily /etc/cron.hourly /etc/cron.weekly /etc/cron.monthly 2>/dev/null

  section "Disques"
  run df -h
  run lsblk

  section "Réseau"
  run ip -br address

  section "Conteneurs (si présents)"
  if command -v docker >/dev/null 2>&1; then
    docker ps --format 'table {{.Names}}\t{{.Image}}\t{{.Ports}}' 2>&1
  else
    echo "(docker absent)"
  fi
} > "$OUT"

echo "Inventaire écrit dans ${OUT}"
echo "Prochaine étape : remplir INVENTAIRE.md à partir de ce fichier."
echo "Attention : ce fichier contient des IP et des noms internes. Ne le publie pas tel quel."
