#!/usr/bin/env bash
# Case 22 : le serveur va chercher sa configuration dans Git et l'applique.
# Lancé toutes les 15 minutes par quiche-gitops.timer.
#
# Pendant le gel (case 12), il ne change rien : il passe en mode vérification
# (--check) et signale seulement les écarts entre Git et le serveur.
#
# Écrit des métriques pour Prometheus (textfile collector, case 15).
set -uo pipefail

REPO_URL="${REPO_URL:?REPO_URL manquant, ex. git@github.com:toi/sortir-de-la-salle-serveur.git}"
BRANCHE="${BRANCHE:-main}"
DOSSIER="${DOSSIER:-/var/lib/quiche-gitops/repo}"
PLAYBOOK="${PLAYBOOK:-cases/08-sortir-les-secrets/solution/site.yml}"
INVENTAIRE="${INVENTAIRE:-cases/22-la-prod-qui-se-deploie-seule/inventaire-local.ini}"
VERIF_GEL="${VERIF_GEL:-/opt/quiche/verif-gel.sh}"
TEXTFILE_DIR="${TEXTFILE_DIR:-/var/lib/node_exporter/textfile}"
CLE_DEPLOIEMENT="${CLE_DEPLOIEMENT:-}"   # clé SSH en lecture seule pour un repo privé
JOURNAL="$(mktemp)"
trap 'rm -f "$JOURNAL"' EXIT

mode="appliquer"
options=()
if [[ -n "$CLE_DEPLOIEMENT" ]]; then
  options+=(--private-key "$CLE_DEPLOIEMENT")
fi
if [[ -x "$VERIF_GEL" || -f "$VERIF_GEL" ]] && ! bash "$VERIF_GEL" >/dev/null 2>&1; then
  mode="verifier"
  options+=(--check --diff)
  echo "Période de gel : mode vérification, rien ne sera modifié."
fi

debut=$(date +%s)
# --full : clone complet. Avec le clone partiel par défaut, la mise à jour suivante
# peut échouer avec « local commits will be lost » (c'est arrivé à Nico).
ansible-pull \
  --url "$REPO_URL" \
  --checkout "$BRANCHE" \
  --directory "$DOSSIER" \
  --full \
  --inventory "$DOSSIER/$INVENTAIRE" \
  "${options[@]}" \
  "$PLAYBOOK" 2>&1 | tee "$JOURNAL"
code=${PIPESTATUS[0]}
fin=$(date +%s)

# "changed=3" dans le récapitulatif d'Ansible : le nombre de choses modifiées (ou à modifier en mode vérification).
changements=$(grep -oE 'changed=[0-9]+' "$JOURNAL" | tail -n 1 | cut -d= -f2)
changements="${changements:-0}"
commit=$(git -C "$DOSSIER" rev-parse --short HEAD 2>/dev/null || echo inconnu)

# Métriques, écrites de façon atomique (même principe qu'à la case 15).
if [[ -d "$TEXTFILE_DIR" ]]; then
  tmp="$(mktemp "$TEXTFILE_DIR/.gitops.XXXXXX")"
  {
    echo "# HELP quiche_gitops_dernier_essai_timestamp_seconds Dernière exécution de ansible-pull."
    echo "# TYPE quiche_gitops_dernier_essai_timestamp_seconds gauge"
    echo "quiche_gitops_dernier_essai_timestamp_seconds $fin"
    echo "# HELP quiche_gitops_succes 1 si la dernière exécution a réussi."
    echo "# TYPE quiche_gitops_succes gauge"
    echo "quiche_gitops_succes{mode=\"$mode\",commit=\"$commit\"} $(( code == 0 ? 1 : 0 ))"
    echo "# HELP quiche_gitops_changements Changements appliqués (ou détectés en mode vérification) au dernier passage."
    echo "# TYPE quiche_gitops_changements gauge"
    echo "quiche_gitops_changements{mode=\"$mode\"} $changements"
    echo "# HELP quiche_gitops_duree_secondes Durée du dernier passage."
    echo "# TYPE quiche_gitops_duree_secondes gauge"
    echo "quiche_gitops_duree_secondes $(( fin - debut ))"
    if [[ $code -eq 0 ]]; then
      echo "# HELP quiche_gitops_dernier_succes_timestamp_seconds Dernière exécution réussie."
      echo "# TYPE quiche_gitops_dernier_succes_timestamp_seconds gauge"
      echo "quiche_gitops_dernier_succes_timestamp_seconds $fin"
    fi
  } > "$tmp"
  # En cas d'échec, on garde l'horodatage du dernier succès précédent.
  if [[ $code -ne 0 && -f "$TEXTFILE_DIR/gitops.prom" ]]; then
    grep -A2 '^# HELP quiche_gitops_dernier_succes' "$TEXTFILE_DIR/gitops.prom" >> "$tmp" || true
  fi
  chmod 0644 "$tmp"
  mv "$tmp" "$TEXTFILE_DIR/gitops.prom"
fi

echo "Mode : $mode, commit : $commit, changements : $changements, code : $code"
exit "$code"
