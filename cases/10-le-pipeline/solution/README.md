# Solution · Le pipeline rejoué sur le dépôt du calendrier

Chaque étape de `ci.yml` a été rejouée sur une copie Git du dépôt, le 10 décembre 2026.

## Sur main

| Étape | Résultat |
| --- | --- |
| shellcheck (tous les scripts des cases, sauf les versions « avant ») | OK |
| ansible-lint sur le playbook de la case 07 | 0 erreur, profil `production` |
| hadolint sur le Dockerfile de la case 09 | OK |
| gitleaks, sans exception | 1 alerte : la fausse clé du `Dockerfile.avant` |
| gitleaks, avec `.gitleaks.toml` | `no leaks found` |
| build de l'image | OK |
| test de la boutique | `/health` répond, 5 produits |

## La branche de Kévin

```
- ('Mini-quiches apéro (lot de 12)', 1490);
+ ('Mini-quiches pour l'apéro (lot de 12)', 1490);
```

```
#7 0.497 sqlite3.OperationalError: near "apéro": syntax error
ERROR: failed to build
```

Job `build` rouge. La pull request ne peut pas être fusionnée. La boutique ne tombe pas.

La correction, pour Kévin : en SQL, une apostrophe dans une chaîne se double. `'Mini-quiches pour l''apéro (lot de 12)'`.

## L'exception gitleaks

Le fichier `.gitleaks.toml` à la racine garde toutes les règles par défaut et n'exclut qu'un seul fichier, avec sa raison écrite.

Le test qui compte : Nico a ajouté un vrai secret dans un autre fichier, après l'exception. gitleaks l'a bloqué. L'exception ne s'applique qu'à ce qu'elle nomme.

## Vérifié avec

actionlint 1.7.12 sur `ci.yml`, gitleaks 8.30.1, ansible-lint 26.11, hadolint, Docker 29. `gitlab-ci.yml` est validé comme YAML, mais n'a pas tourné sur un vrai runner GitLab.
