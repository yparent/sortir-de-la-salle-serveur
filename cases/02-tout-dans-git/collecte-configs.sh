#!/usr/bin/env bash
# Case 02 · Copie les configurations utiles du serveur dans un dépôt Git local.
# Lit le système, n'y modifie rien. Écrit uniquement dans le dossier cible.
# Usage : sudo bash collecte-configs.sh ~/infra-quiche

set -euo pipefail

if [ $# -ne 1 ]; then
  echo "Usage : sudo bash $0 <dossier du dépôt>"
  exit 1
fi

DEST="$1"
HOST="$(hostname)"
BASE="${DEST}/${HOST}"

if [ ! -d "${DEST}/.git" ]; then
  echo "${DEST} n'est pas un dépôt Git. Lance d'abord : git init ${DEST}"
  exit 1
fi

mkdir -p "${BASE}"

# nginx : configuration des sites, sans les certificats
if [ -d /etc/nginx ]; then
  mkdir -p "${BASE}/nginx"
  cp -a /etc/nginx/nginx.conf "${BASE}/nginx/" 2>/dev/null || true
  for dir in sites-available conf.d; do
    if [ -d "/etc/nginx/${dir}" ]; then
      cp -a "/etc/nginx/${dir}" "${BASE}/nginx/"
    fi
  done
  echo "nginx : copié"
else
  echo "nginx : absent, ignoré"
fi

# systemd : uniquement les unités locales, pas celles fournies par les paquets
mkdir -p "${BASE}/systemd"
found_units=0
for unit in /etc/systemd/system/*.service /etc/systemd/system/*.timer; do
  [ -f "${unit}" ] || continue
  [ -L "${unit}" ] && continue   # les liens symboliques pointent vers des unités de paquets
  cp -a "${unit}" "${BASE}/systemd/"
  found_units=1
done
[ "${found_units}" -eq 1 ] && echo "systemd : unités locales copiées" || echo "systemd : aucune unité locale"

# crontabs
mkdir -p "${BASE}/cron"
crontab -l -u root > "${BASE}/cron/root.crontab" 2>/dev/null || rm -f "${BASE}/cron/root.crontab"
if [ -d /var/spool/cron/crontabs ]; then
  for tab in /var/spool/cron/crontabs/*; do
    [ -f "${tab}" ] || continue
    cp "${tab}" "${BASE}/cron/$(basename "${tab}").crontab"
  done
fi
if [ -d /etc/cron.d ]; then
  cp -a /etc/cron.d "${BASE}/cron/cron.d"
fi
echo "cron : copié"

# Rendre les fichiers lisibles par l'utilisateur qui a lancé sudo
if [ -n "${SUDO_USER:-}" ]; then
  chown -R "${SUDO_USER}:" "${DEST}"
fi

echo
echo "Recherche de secrets probables dans ${BASE} :"
if grep -rniE "password|passwd|secret|token|api[_-]?key|private" "${BASE}" ; then
  echo
  echo "ATTENTION : vérifie chaque ligne ci-dessus avant de commiter."
  echo "Retire les valeurs sensibles des fichiers. Elles seront chiffrées à la case 08."
else
  echo "Aucun mot suspect trouvé. Relis quand même ce que tu commites avec git diff --staged."
fi
