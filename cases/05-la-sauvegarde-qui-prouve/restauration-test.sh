#!/usr/bin/env bash
# Case 05 · Le seul test qui compte : restaurer, puis vérifier.
# Restaure la dernière sauvegarde dans un dossier temporaire, contrôle l'intégrité,
# compare avec la prod et calcule le vrai RPO grâce à la ligne témoin.
# Ne touche jamais à la base de production.
# Usage : sudo bash restauration-test.sh

set -euo pipefail

# shellcheck source=/dev/null
source /etc/quiche/restic.env

DB_PROD="${QUICHE_DB:-/var/lib/quiche/quiche.db}"
CIBLE="$(mktemp -d /tmp/restauration-test.XXXXXX)"
trap 'rm -rf "$CIBLE"' EXIT
DEBUT=$SECONDS

echo "Restauration de la dernière sauvegarde dans ${CIBLE}"
restic restore latest --tag quiche --target "$CIBLE" --include /var/backups/quiche >/dev/null

# Les noms contiennent la date (quiche-AAAAMMJJ-HHMMSS.db) : le tri alphabétique suffit.
BASE_RESTAUREE="$(find "$CIBLE/var/backups/quiche" -name 'quiche-*.db' -type f | sort -r | head -n 1)"
if [ -z "$BASE_RESTAUREE" ]; then
  echo "ÉCHEC : aucune base dans la sauvegarde."
  exit 1
fi
DUREE=$((SECONDS - DEBUT))

python3 - "$BASE_RESTAUREE" "$DB_PROD" "$DUREE" <<'PY'
import sqlite3, sys
from datetime import datetime, timezone

restauree, prod, duree = sys.argv[1], sys.argv[2], int(sys.argv[3])
echecs = 0

r = sqlite3.connect(f"file:{restauree}?mode=ro", uri=True)
integrite = r.execute("PRAGMA integrity_check").fetchone()[0]
print(f"  Intégrité de la base restaurée : {integrite}")
if integrite != "ok":
    echecs += 1

nb_r = r.execute("SELECT COUNT(*) FROM produits").fetchone()[0]
try:
    p = sqlite3.connect(f"file:{prod}?mode=ro", uri=True)
    nb_p = p.execute("SELECT COUNT(*) FROM produits").fetchone()[0]
    statut = "OK" if nb_r == nb_p else "ÉCART"
    print(f"  Produits : {nb_r} restaurés, {nb_p} en prod  [{statut}]")
    if nb_r != nb_p:
        echecs += 1
except sqlite3.Error:
    print(f"  Produits restaurés : {nb_r} (base de prod illisible, comparaison impossible)")

dernier = r.execute("SELECT MAX(cree_le) FROM temoin").fetchone()[0]
if dernier is None:
    print("  Témoin : aucune ligne. Lance temoin.sh avant de sauvegarder.")
    echecs += 1
else:
    moment = datetime.strptime(dernier, "%Y-%m-%d %H:%M:%S").replace(tzinfo=timezone.utc)
    minutes = int((datetime.now(timezone.utc) - moment).total_seconds() // 60)
    print(f"  Dernier témoin restauré : {dernier} UTC")
    print(f"  RPO réel si la prod mourait maintenant : {minutes} minute(s) de données perdues")

print(f"  Durée de la restauration : {duree} s")
print()
print("RESTAURATION VALIDÉE" if echecs == 0 else f"RESTAURATION EN ÉCHEC ({echecs} problème(s))")
sys.exit(1 if echecs else 0)
PY
