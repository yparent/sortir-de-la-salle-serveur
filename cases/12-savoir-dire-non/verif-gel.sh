#!/usr/bin/env bash
# Case 12 : bloque un déploiement pendant la période de gel.
#
# Variables :
#   GEL_DEBUT      premier jour gelé (AAAA-MM-JJ), défaut 2026-12-18
#   GEL_FIN        dernier jour gelé (AAAA-MM-JJ), défaut 2027-01-03
#   EXCEPTION_GEL  si renseignée, laisse passer et l'écrit dans les logs
#   AUJOURDHUI     pour tester une date (AAAA-MM-JJ), défaut : la date du jour
#
# Code de sortie : 0 si le déploiement peut partir, 1 sinon.
set -euo pipefail

GEL_DEBUT="${GEL_DEBUT:-2026-12-18}"
GEL_FIN="${GEL_FIN:-2027-01-03}"
AUJOURDHUI="${AUJOURDHUI:-$(TZ=Europe/Paris date +%F)}"
EXCEPTION_GEL="${EXCEPTION_GEL:-}"

for d in "$GEL_DEBUT" "$GEL_FIN" "$AUJOURDHUI"; do
  if ! [[ "$d" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]]; then
    echo "Date invalide : '$d' (format attendu AAAA-MM-JJ)" >&2
    exit 1
  fi
done

# Les dates au format AAAA-MM-JJ se comparent comme du texte.
if [[ "$AUJOURDHUI" < "$GEL_DEBUT" || "$AUJOURDHUI" > "$GEL_FIN" ]]; then
  echo "Pas de gel le $AUJOURDHUI. Le déploiement peut partir."
  exit 0
fi

if [[ -n "$EXCEPTION_GEL" ]]; then
  echo "GEL du $GEL_DEBUT au $GEL_FIN, mais exception accordée :"
  echo "  $EXCEPTION_GEL"
  echo "Pense à vider EXCEPTION_GEL après le déploiement."
  exit 0
fi

echo "GEL du $GEL_DEBUT au $GEL_FIN : pas de mise en prod le $AUJOURDHUI." >&2
echo "Exception : demande écrite, validée par le métier ET la technique," >&2
echo "puis renseigne EXCEPTION_GEL avec la référence." >&2
exit 1
