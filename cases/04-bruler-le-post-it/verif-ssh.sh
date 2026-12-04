#!/usr/bin/env bash
# Case 04 · Vérifie la configuration SSH EFFECTIVE du serveur.
# Lit seulement. Ne modifie rien.
# Usage : sudo bash verif-ssh.sh

set -uo pipefail

if ! sshd -t; then
  echo "ERREUR : la configuration sshd est invalide. Ne recharge surtout pas le service."
  exit 1
fi
echo "Syntaxe sshd : OK"
echo

# sshd -T affiche les valeurs réellement appliquées, après lecture de tous les fichiers.
EFFECTIF="$(sshd -T 2>/dev/null)"
ECHECS=0

verifie() {
  local option="$1" attendu="$2" valeur
  valeur="$(printf '%s\n' "$EFFECTIF" | awk -v o="$option" '$1 == o {print $2; exit}')"
  if [ "$valeur" = "$attendu" ]; then
    printf '  OK        %-30s %s\n' "$option" "$valeur"
  else
    printf '  A REVOIR  %-30s %s (attendu : %s)\n' "$option" "${valeur:-absent}" "$attendu"
    ECHECS=$((ECHECS + 1))
  fi
}

echo "Configuration effective :"
verifie permitrootlogin no
verifie pubkeyauthentication yes
verifie passwordauthentication no
verifie kbdinteractiveauthentication no
verifie maxauthtries 3
verifie x11forwarding no

echo
if [ "$ECHECS" -eq 0 ]; then
  echo "Tout est bon. Teste une NOUVELLE connexion avant de fermer ta session actuelle."
else
  echo "$ECHECS option(s) à revoir."
  echo "Piste n°1 : un autre fichier de /etc/ssh/sshd_config.d/ est lu avant le tien."
  for f in /etc/ssh/sshd_config.d/*.conf; do
    [ -e "$f" ] && printf '    %s\n' "$(basename "$f")"
  done
fi
