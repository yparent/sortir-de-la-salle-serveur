#!/usr/bin/env bash
# Case 08 · Installe un hook Git qui bloque tout commit contenant un secret en clair.
# À lancer à la racine de ton dépôt infra-quiche.
# Prérequis : gitleaks installé (https://github.com/gitleaks/gitleaks).
# Usage : bash installer-hook-gitleaks.sh

set -euo pipefail

if ! command -v gitleaks >/dev/null 2>&1; then
  echo "gitleaks n'est pas installé. Voir https://github.com/gitleaks/gitleaks"
  exit 1
fi

HOOK="$(git rev-parse --git-path hooks)/pre-commit"

if [ -e "$HOOK" ] && ! grep -q "gitleaks" "$HOOK"; then
  echo "Un hook pre-commit existe déjà : $HOOK"
  echo "Ajoute-lui la ligne suivante à la main :"
  echo "  gitleaks git --pre-commit --staged --redact --verbose"
  exit 1
fi

cat > "$HOOK" <<'EOF'
#!/usr/bin/env bash
# Hook installé par la case 08 de #SortirDeLaSalleServeur.
# Bloque le commit si gitleaks trouve un secret dans les fichiers ajoutés.
gitleaks git --pre-commit --staged --redact --verbose
EOF
chmod +x "$HOOK"

echo "Hook installé : $HOOK"
echo "Teste-le : écris un faux secret dans un fichier, git add, git commit. Le commit doit être refusé."
