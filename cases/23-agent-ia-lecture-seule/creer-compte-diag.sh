#!/usr/bin/env bash
# Case 23 : crée le compte « diag-ia », qui peut LIRE l'état du serveur et rien d'autre.
# C'est ce compte qu'utilise l'agent IA. La lecture seule est garantie par les droits Linux,
# pas par une consigne dans un prompt.
#
# Usage : sudo bash creer-compte-diag.sh
set -euo pipefail

COMPTE="diag-ia"

if [[ $EUID -ne 0 ]]; then
  echo "À lancer avec sudo." >&2
  exit 1
fi

if ! id "$COMPTE" >/dev/null 2>&1; then
  useradd --create-home --shell /bin/bash --comment "Agent IA de diagnostic, lecture seule" "$COMPTE"
  echo "Compte $COMPTE créé."
fi

# Le groupe systemd-journal permet de lire tout le journal, sans pouvoir l'effacer.
usermod --groups systemd-journal "$COMPTE"

# Vérifications : ce compte ne doit avoir AUCUN de ces droits.
probleme=0
for groupe in sudo wheel docker adm lxd libvirt; do
  if id -nG "$COMPTE" | tr ' ' '\n' | grep -qx "$groupe"; then
    echo "ATTENTION : $COMPTE est dans le groupe $groupe. Retire-le : gpasswd -d $COMPTE $groupe" >&2
    probleme=1
  fi
done
if sudo -l -U "$COMPTE" 2>/dev/null | grep -q "may run"; then
  echo "ATTENTION : $COMPTE a des droits sudo. Supprime-les." >&2
  probleme=1
fi

install -m 0755 "$(dirname "$0")/collecte-diag.sh" /usr/local/bin/collecte-diag

echo "Groupes de $COMPTE : $(id -nG "$COMPTE")"
if [[ $probleme -eq 0 ]]; then
  echo "OK : pas de sudo, pas de docker. Test : sudo -u $COMPTE collecte-diag | less"
fi
exit "$probleme"
