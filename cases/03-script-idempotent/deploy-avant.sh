#!/bin/bash
# Case 03 · Le script de déploiement de Nico, tel qu'il tourne depuis 2019.
# VOLONTAIREMENT CASSÉ. Uniquement sur ta VM de test.
# Lance-le deux fois de suite et regarde ce qui se passe.
# Usage : sudo bash deploy-avant.sh

APP_SRC="$(cd "$(dirname "$0")/../../quiche-app" && pwd)"

mkdir /opt/quiche
cp "$APP_SRC"/app.py "$APP_SRC"/schema.sql "$APP_SRC"/seed.sql /opt/quiche/

useradd --system --shell /usr/sbin/nologin quiche

mkdir /etc/quiche
echo "QUICHE_PORT=8000" >> /etc/quiche/quiche.env
echo "QUICHE_DB=/var/lib/quiche/quiche.db" >> /etc/quiche/quiche.env
echo "QUICHE_BANNIERE=\"Livraison en 24h partout en Lorraine\"" >> /etc/quiche/quiche.env

mkdir /var/lib/quiche
chown quiche /var/lib/quiche

runuser -u quiche -- env QUICHE_DB=/var/lib/quiche/quiche.db python3 /opt/quiche/app.py init-db
runuser -u quiche -- env QUICHE_DB=/var/lib/quiche/quiche.db python3 /opt/quiche/app.py seed

cp "$APP_SRC"/quiche-app.service /etc/systemd/system/
systemctl daemon-reload
systemctl enable quiche-app
systemctl restart quiche-app

echo "Déploiement terminé !"
