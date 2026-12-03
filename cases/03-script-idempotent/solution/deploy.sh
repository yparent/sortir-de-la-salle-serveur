#!/usr/bin/env bash
# Case 03 · Solution : le même déploiement, idempotent.
# Relance-le autant de fois que tu veux : la deuxième fois, il ne change rien.
# Usage : sudo bash deploy.sh

set -euo pipefail

APP_SRC="$(cd "$(dirname "$0")/../../../quiche-app" && pwd)"
ENV_FILE=/etc/quiche/quiche.env
UNIT=/etc/systemd/system/quiche-app.service
DB=/var/lib/quiche/quiche.db
CHANGEMENTS=0

changement() {
  echo "  modifié : $1"
  CHANGEMENTS=$((CHANGEMENTS + 1))
}

# Copie un fichier seulement s'il est différent. Renvoie 0 s'il a été modifié.
copie_si_diff() {
  local src="$1" dest="$2" mode="$3"
  if ! cmp -s "$src" "$dest"; then
    install -m "$mode" "$src" "$dest"
    changement "$dest"
    return 0
  fi
  return 1
}

# Ajoute une ligne à un fichier seulement si elle n'y est pas déjà.
ligne_presente() {
  local ligne="$1" fichier="$2"
  if ! grep -qxF "$ligne" "$fichier" 2>/dev/null; then
    echo "$ligne" >> "$fichier"
    changement "$fichier ($ligne)"
  fi
}

echo "Déploiement de Quiche & Clic"

# 1. Utilisateur système : on le crée seulement s'il n'existe pas.
if ! id quiche >/dev/null 2>&1; then
  useradd --system --home-dir /var/lib/quiche --shell /usr/sbin/nologin quiche
  changement "utilisateur quiche"
fi

# 2. Dossiers : install -d ne râle pas s'ils existent déjà, et fixe les droits.
install -d -m 755 /opt/quiche /etc/quiche
install -d -m 750 -o quiche -g quiche /var/lib/quiche

# 3. Code de l'appli.
CODE_CHANGE=0
for f in app.py schema.sql seed.sql; do
  copie_si_diff "$APP_SRC/$f" "/opt/quiche/$f" 644 && CODE_CHANGE=1
done

# 4. Configuration : chaque ligne une seule fois.
touch "$ENV_FILE"
CONF_AVANT="$(sha256sum "$ENV_FILE")"
ligne_presente "QUICHE_PORT=8000" "$ENV_FILE"
ligne_presente "QUICHE_DB=$DB" "$ENV_FILE"
ligne_presente 'QUICHE_BANNIERE="Livraison en 24h partout en Lorraine"' "$ENV_FILE"
[ "$CONF_AVANT" != "$(sha256sum "$ENV_FILE")" ] && CODE_CHANGE=1

# 5. Base : CREATE TABLE IF NOT EXISTS, sans risque. Le catalogue seulement si la table est vide.
runuser -u quiche -- env QUICHE_DB="$DB" python3 /opt/quiche/app.py init-db >/dev/null
NB_PRODUITS="$(runuser -u quiche -- env QUICHE_DB="$DB" python3 /opt/quiche/app.py count)"
if [ "$NB_PRODUITS" -eq 0 ]; then
  runuser -u quiche -- env QUICHE_DB="$DB" python3 /opt/quiche/app.py seed >/dev/null
  changement "catalogue inséré"
fi

# 6. Service systemd : on recharge seulement si l'unité a changé.
if copie_si_diff "$APP_SRC/quiche-app.service" "$UNIT" 644; then
  systemctl daemon-reload
  CODE_CHANGE=1
fi
if ! systemctl is-enabled --quiet quiche-app; then
  systemctl enable quiche-app
  changement "service activé au démarrage"
fi

# 7. Redémarrage seulement si quelque chose a changé, ou si le service ne tourne pas.
if [ "$CODE_CHANGE" -eq 1 ] || ! systemctl is-active --quiet quiche-app; then
  systemctl restart quiche-app
  changement "service redémarré"
fi

# 8. Le vrai test : la boutique répond-elle ? Pas de « Déploiement terminé ! » sur parole.
for _ in 1 2 3 4 5 6 7 8 9 10; do
  if curl -fsS http://127.0.0.1:8000/health >/dev/null 2>&1; then
    echo "Boutique en ligne. Changements effectués : $CHANGEMENTS"
    exit 0
  fi
  sleep 1
done

echo "ERREUR : la boutique ne répond pas sur /health. Regarde : journalctl -u quiche-app -n 50" >&2
exit 1
