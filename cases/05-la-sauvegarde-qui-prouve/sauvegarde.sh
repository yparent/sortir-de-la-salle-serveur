#!/usr/bin/env bash
# Case 05 · Sauvegarde de la boutique avec restic.
# 1. copie cohérente de la base SQLite (jamais le fichier copié à chaud)
# 2. envoi dans le dépôt restic, hors du serveur
# 3. rétention : 7 sauvegardes quotidiennes, 4 hebdomadaires
# Usage : sudo bash sauvegarde.sh

set -euo pipefail

# shellcheck source=/dev/null
source /etc/quiche/restic.env

DB="${QUICHE_DB:-/var/lib/quiche/quiche.db}"
DUMP_DIR=/var/backups/quiche
STAMP="$(date +%Y%m%d-%H%M%S)"
COPIE="${DUMP_DIR}/quiche-${STAMP}.db"

install -d -m 700 "$DUMP_DIR"

# Copie cohérente : l'API backup de SQLite gère les écritures en cours.
# Un cp du fichier pendant qu'une commande s'enregistre peut donner une base corrompue.
python3 - "$DB" "$COPIE" <<'PY'
import sqlite3, sys
source = sqlite3.connect(sys.argv[1], timeout=10)
copie = sqlite3.connect(sys.argv[2])
source.backup(copie)
copie.close()
source.close()
PY
echo "Copie cohérente de la base : ${COPIE}"

# On garde les 3 dernières copies locales, restic garde l'historique.
find "$DUMP_DIR" -name 'quiche-*.db' -type f -printf '%T@ %p\n' \
  | sort -rn | tail -n +4 | cut -d' ' -f2- | xargs -r rm -f

restic backup --tag quiche "$DUMP_DIR" /etc/quiche
restic forget --tag quiche --keep-daily 7 --keep-weekly 4 --prune

echo "Sauvegarde terminée. Elle ne vaut rien tant que restauration-test.sh n'est pas passé."
