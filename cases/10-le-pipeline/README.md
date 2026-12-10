# Case 10 · Le pipeline

Durée : 30 minutes

## L'histoire

Kévin trouve que « Mini-quiches apéro » sonne mal. Il ouvre `seed.sql` dans l'interface web de GitHub, écrit « Mini-quiches pour l'apéro », et commite directement sur `main`.
Une apostrophe dans une chaîne SQL. Au déploiement suivant, la base refuse le catalogue. La boutique tombe 40 minutes.

## Le défi

Mettre un pipeline qui teste chaque modification avant qu'elle n'arrive en prod, et interdire de fusionner quand il est rouge.

## Les étapes

1. Copie le pipeline dans ton dépôt :

   - GitHub : `ci.yml` vers `.github/workflows/ci.yml`
   - GitLab : `gitlab-ci.yml` vers `.gitlab-ci.yml`

   Adapte les trois chemins de la section `env` (ou `variables`) à ton dépôt.

2. Pousse, et regarde les trois jobs tourner :

   | Job | Ce qu'il vérifie |
   | --- | --- |
   | lint | shellcheck sur les scripts, ansible-lint sur le playbook, hadolint sur le Dockerfile |
   | secrets | gitleaks sur tout l'historique, pas seulement le dernier commit |
   | build | construit l'image, lance la boutique, vérifie `/health` et les 5 quiches |

   Le job `build` ne démarre que si `lint` et `secrets` sont verts.

3. Rejoue le coup de Kévin sur une branche :

   ```bash
   git switch -c kevin-corrige-une-faute
   sed -i "s/'Mini-quiches apéro (lot de 12)'/'Mini-quiches pour l'apéro (lot de 12)'/" quiche-app/seed.sql
   git commit -am "Correction d'une faute"
   git push -u origin kevin-corrige-une-faute
   ```

   Ouvre la pull request. Le job `build` passe au rouge :

   ```
   sqlite3.OperationalError: near "apéro": syntax error
   ```

   L'étage de test du Dockerfile de la case 09 a fait son travail : il insère le catalogue avant de construire l'image.

4. Rends la règle obligatoire. Sur GitHub : Settings, Rules, Rulesets, New branch ruleset.
   - Cible : la branche `main`.
   - Coche « Require a pull request before merging ».
   - Coche « Require status checks to pass » et ajoute les jobs `lint`, `secrets` et `build`.
   - Laisse la liste « Bypass list » vide. Personne ne contourne. Même le patron.

   Sur GitLab : Settings, Merge requests, « Pipelines must succeed ».

## Le faux positif

Sur le dépôt du calendrier, gitleaks a bloqué le `Dockerfile.avant` de la case 09 : il contient une fausse clé API, mise exprès pour montrer la fuite.

Mauvaise réponse : désactiver gitleaks, ou commiter avec `--no-verify`.
Bonne réponse : une exception écrite, justifiée et versionnée. C'est le fichier `.gitleaks.toml` à la racine du dépôt. Les règles par défaut restent actives : un vrai secret ajouté ailleurs est toujours bloqué.

## Critère de réussite

- Le pipeline est vert sur `main`.
- La branche de Kévin est rouge, avec l'erreur SQL dans les logs.
- Le bouton de fusion est bloqué tant que le pipeline est rouge.

## L'IA en renfort

Elle génère un fichier de pipeline en une minute. Ensuite, demande-lui d'expliquer chaque ligne.
La règle : si tu ne peux pas réexpliquer une ligne à ton tour, tu ne la commites pas. Un pipeline que personne ne comprend finit désactivé le jour où il bloque.

## La prise de hauteur

La CI n'est pas là pour fliquer Kévin. Elle est là pour qu'il puisse contribuer sans risque.
Un bon garde-fou ouvre la porte aux autres.

## Partage

Poste la capture de ta pull request bloquée par le pipeline avec `#SortirDeLaSalleServeur`.

Ce que donne le pipeline sur le dépôt du calendrier est dans [solution/](solution/).

Demain, case 11 : Nico clique 47 fois dans une console web. Et ne sait plus ce qu'il a coché.
