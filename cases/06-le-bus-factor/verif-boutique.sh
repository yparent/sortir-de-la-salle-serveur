#!/usr/bin/env bash
# Case 06 · Est-ce que la boutique va bien ? Une réponse lisible par quelqu'un qui n'est pas admin.
# Lit seulement. Ne modifie rien.
# Usage : bash verif-boutique.sh

set -uo pipefail

URL="${QUICHE_URL:-http://127.0.0.1:8000}"
DB_DIR="${QUICHE_DB_DIR:-/var/lib/quiche}"
PROBLEMES=0

ok()  { printf '  [OK]   %s\n' "$1"; }
ko()  { printf '  [KO]   %s\n         -> %s\n' "$1" "$2"; PROBLEMES=$((PROBLEMES + 1)); }

echo "Vérification de la boutique Quiche & Clic"

if systemctl is-active --quiet quiche-app; then
  ok "Le service quiche-app tourne"
else
  ko "Le service quiche-app est arrêté" "Étape 3 du runbook : le redémarrer"
fi

if curl -fsS --max-time 5 "${URL}/health" >/dev/null 2>&1; then
  ok "La boutique répond sur /health"
else
  ko "La boutique ne répond pas sur /health" "Étape 4 du runbook : lire les logs"
fi

NB="$(curl -fsS --max-time 5 "${URL}/api/produits" 2>/dev/null \
  | python3 -c 'import json, sys; print(len(json.load(sys.stdin)))' 2>/dev/null || echo 0)"
if [ "$NB" -gt 0 ]; then
  ok "Le catalogue affiche ${NB} produits"
else
  ko "Le catalogue est vide ou illisible" "Étape 6 du runbook : appeler Nico ou restaurer (case 05)"
fi

if [ -d "$DB_DIR" ]; then
  UTILISE="$(df --output=pcent "$DB_DIR" | tail -n 1 | tr -dc '0-9')"
  if [ "$UTILISE" -lt 90 ]; then
    ok "Disque de la base rempli à ${UTILISE} %"
  else
    ko "Disque de la base rempli à ${UTILISE} %" "Étape 5 du runbook : libérer de la place"
  fi
fi

echo
if [ "$PROBLEMES" -eq 0 ]; then
  echo "TOUT VA BIEN. Tu peux prévenir Hubert que la boutique est en ligne."
else
  echo "${PROBLEMES} PROBLÈME(S). Suis le runbook à l'étape indiquée."
fi
exit "$PROBLEMES"
