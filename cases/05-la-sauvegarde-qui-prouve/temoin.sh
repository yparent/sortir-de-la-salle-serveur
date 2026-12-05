#!/usr/bin/env bash
# Case 05 · Insère une ligne témoin horodatée dans la base de la boutique.
# À lancer par cron toutes les heures (toutes les minutes pendant l'exercice).
# Après une restauration, le témoin le plus récent dit jusqu'où remontent vraiment tes données.
# Usage : sudo bash temoin.sh

set -euo pipefail

DB="${QUICHE_DB:-/var/lib/quiche/quiche.db}"

INSERT='import sqlite3, sys
conn = sqlite3.connect(sys.argv[1], timeout=5)
with conn:
    cur = conn.execute("INSERT INTO temoin DEFAULT VALUES")
    ligne = conn.execute("SELECT id, cree_le FROM temoin WHERE id = ?", (cur.lastrowid,)).fetchone()
print(f"Témoin n°{ligne[0]} inséré à {ligne[1]} UTC")'

# On écrit avec l'utilisateur de la boutique pour ne pas lui voler ses fichiers.
if id quiche >/dev/null 2>&1; then
  runuser -u quiche -- python3 -c "$INSERT" "$DB"
else
  python3 -c "$INSERT" "$DB"
fi
