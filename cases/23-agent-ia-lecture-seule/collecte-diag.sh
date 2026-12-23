#!/usr/bin/env bash
# Case 23 : rassemble l'état du serveur pour un diagnostic, en lecture seule.
# Ne modifie rien, n'a besoin d'aucun droit root.
# Masque ce qui ne doit pas partir vers une IA : adresses IP publiques, e-mails, jetons.
#
# Usage : collecte-diag [minutes]       (défaut : 30 dernières minutes)
#         collecte-diag 60 > diag.md
set -uo pipefail

MINUTES="${1:-30}"
PROMETHEUS="${PROMETHEUS:-http://127.0.0.1:9090}"
ALERTMANAGER="${ALERTMANAGER:-http://127.0.0.1:9093}"
SERVICES="${SERVICES:-quiche-app.service caddy.service docker.service}"
TEXTFILE_DIR="${TEXTFILE_DIR:-/var/lib/node_exporter/textfile}"

masquer() {
  # IPv4 sauf 127.x et réseaux privés, e-mails, jetons et mots de passe dans les URL ou les variables.
  sed -E \
    -e 's/\b([0-9]{1,3}\.){3}[0-9]{1,3}\b/&§/g' \
    -e 's/\b(127\.[0-9.]+|10\.[0-9.]+|192\.168\.[0-9.]+|172\.(1[6-9]|2[0-9]|3[01])\.[0-9.]+)§/\1/g' \
    -e 's/\b([0-9]{1,3}\.){3}[0-9]{1,3}§/[IP masquée]/g' \
    -e 's/(Bearer )[A-Za-z0-9._~+\/=-]+/\1[masqué]/g' \
    -e 's/\b([A-Z0-9_]*(KEY|TOKEN|SECRET|PASSWORD|PASSWD|CLE_API|MOT_DE_PASSE)[A-Z0-9_]*=)[^ ]+/\1[masqué]/g' \
    -e 's/[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}/[e-mail masqué]/g' \
    -e 's/((token|password|passwd|secret|api[_-]?key|motdepasse)["'"'"' ]*[:=][ "'"'"']*)[^ "'"'"',&]+/\1[masqué]/Ig' \
    -e 's/\b(sk|pk|rk)_(live|test)_[A-Za-z0-9]+/[clé masquée]/g'
}

section() { printf '\n## %s\n\n```\n' "$1"; }
fin() { printf '```\n'; }

{
  printf '# Diagnostic de %s, %s\n' "$(hostname)" "$(date '+%F %H:%M %Z')"
  printf '\nCollecté en lecture seule sur les %s dernières minutes. Données sensibles masquées.\n' "$MINUTES"

  section "Machine"
  uptime
  echo
  df -h -x tmpfs -x devtmpfs -x overlay 2>/dev/null
  echo
  free -h
  fin

  section "Services"
  for s in $SERVICES; do
    systemctl --no-pager --lines=5 status "$s" 2>&1 | head -n 12
    echo
  done
  fin

  section "Alertes en cours (Prometheus)"
  curl -fsS -m 5 "$PROMETHEUS/api/v1/alerts" 2>/dev/null \
    | python3 -c 'import sys,json
d=json.load(sys.stdin)["data"]["alerts"]
print("\n".join("%-8s %s %s" % (a["state"], a["labels"].get("alertname"), a["annotations"].get("resume", "")) for a in d) or "Aucune alerte.")' \
    2>/dev/null || echo "Prometheus injoignable."
  fin

  section "Ce qu'Alertmanager a reçu"
  curl -fsS -m 5 "$ALERTMANAGER/api/v2/alerts?silenced=false&inhibited=false" 2>/dev/null \
    | python3 -c 'import sys,json
d=json.load(sys.stdin)
print("\n".join("%s depuis %s" % (a["labels"].get("alertname"), a["startsAt"][:16]) for a in d) or "Rien.")' \
    2>/dev/null || echo "Alertmanager injoignable."
  fin

  section "Dernier déploiement GitOps (case 22)"
  grep -v '^#' "$TEXTFILE_DIR/gitops.prom" 2>/dev/null || echo "Pas de métrique GitOps."
  fin

  section "Erreurs et avertissements du journal ($MINUTES dernières minutes)"
  journalctl --no-pager -p warning --since "-${MINUTES}min" -o short-iso 2>&1 | tail -n 80
  fin

  section "Journal de la boutique ($MINUTES dernières minutes, 40 dernières lignes)"
  journalctl --no-pager -u quiche-app.service --since "-${MINUTES}min" -o short-iso 2>&1 | tail -n 40
  fin
} | masquer
