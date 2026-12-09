#!/bin/sh
# Case 09 · Démarrage de la boutique dans le conteneur.
# Crée les tables si besoin, insère le catalogue seulement si la base est vide, puis lance le serveur.
set -eu

python3 app.py init-db
if [ "$(python3 app.py count)" -eq 0 ]; then
  python3 app.py seed
fi

# exec : le serveur remplace le shell et reçoit directement les signaux d'arrêt (docker stop).
exec python3 app.py serve
