# Solution de la case 22

## Fichiers

- `../gitops-run.sh` : lance `ansible-pull`, choisit le mode (appliquer ou vérifier) selon le gel, écrit les métriques ;
- `../systemd/quiche-gitops.service` et `.timer` : toutes les 15 minutes ;
- `../gitops.env.example` : l'URL du repo, le playbook, la clé de déploiement ;
- `../inventaire-local.ini` : le groupe `[quiche]` de la case 07, qui devient la machine locale ;
- `../alerte-gitops.yml` : deux alertes, GitOps en panne et écart pendant le gel.

## Ce que Nico a testé

Sur un dépôt Git de test, avec un playbook qui écrit un fichier :

| Situation | Mode | Résultat |
| --- | --- | --- |
| Premier passage, hors gel | appliquer | 1 changement, fichier créé |
| Deuxième passage | appliquer | 0 changement |
| Fichier modifié à la main, puis passage | appliquer | 1 changement, la modif à la main est écrasée |
| Nouveau commit pendant le gel | vérifier | 1 écart signalé, rien n'est modifié |
| Même chose avec `EXCEPTION_GEL` | appliquer | le commit est appliqué |
| Fichier modifié à la main pendant le gel | vérifier | 1 écart signalé, la modif reste (et l'alerte part) |
| Repo injoignable | appliquer | code d'erreur, l'horodatage du dernier succès est conservé |

## Ce que ça change pour Nico

- Mettre la boutique à jour, c'est fusionner une pull request. Le pipeline (case 10) teste, la branche est protégée, le serveur applique. Nico peut être en congé (case 19).
- Son ordinateur portable n'a plus besoin des droits root sur la prod, ni de la clé de déchiffrement.
- « Qui a changé quoi, quand ? » : `git log`. Chaque changement de la prod a un auteur, une date et une relecture.
- Le prestataire de Noël n'a pas besoin de toucher au serveur pour corriger une config : il ouvre une pull request.

## Les pièges

- **Le clone partiel.** Par défaut, `ansible-pull` fait un clone de profondeur 1. Au passage suivant, il a refusé d'avancer avec « local commits will be lost ». `--full` règle le problème. Nico l'a découvert au quatrième test.
- **`--only-if-changed`.** L'option est tentante (ne rien faire si Git n'a pas bougé), mais elle désactive la correction des modifications faites à la main. Ici, on lance le playbook à chaque passage : il est idempotent (case 03), donc un passage sans changement ne fait rien.
- **Une clé de déploiement avec droit d'écriture.** Si le serveur est compromis, l'attaquant peut pousser dans ton repo. Lecture seule, toujours.
- **Une branche `main` non protégée.** Tout ce qui y arrive part en prod en 15 minutes. La protection de la case 10 devient obligatoire.
- **Le gel oublié.** Sans la vérification de la case 12, un commit fusionné le 24 décembre partirait en prod le 24 décembre. Le mode vérification garde la boucle active (on voit les écarts) sans rien modifier.
- **Le silence.** Si le timer s'arrête ou si `ansible-pull` échoue en boucle, personne ne le voit. D'où la métrique du dernier succès et l'alerte `GitOpsEnPanne`.
