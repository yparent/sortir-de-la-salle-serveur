# Case 24 : le rush, et les 5 chiffres qui le prouvent

24 décembre, 11 h. Quiche & Clic vit sa plus grosse matinée de l'année. Nico est en congé, le gel tient jusqu'au 3 janvier, le prestataire d'astreinte n'a pas été appelé une seule fois.

Hubert passe dans le bureau vide et demande à Josiane : « On est meilleurs qu'il y a un mois, oui ou non ? Pas une impression, un chiffre. »

Ce chiffre existe. Il y en a même cinq, et ils sont déjà dans l'historique Git.

## Les 5 métriques DORA

DORA, ici, c'est le programme de recherche DevOps Research and Assessment (dora.dev). Rien à voir avec le règlement européen DORA sur la résilience des banques et assurances.

Depuis 2024, DORA suit cinq métriques de livraison, rangées en deux familles.

Débit :
1. Délai de livraison (change lead time) : temps entre un commit et sa mise en production.
2. Fréquence de déploiement : combien de mises en prod sur une période.
3. Temps de rétablissement après un déploiement raté (failed deployment recovery time).

Instabilité :
4. Taux d'échec des changements (change fail rate) : part des déploiements qui demandent une intervention immédiate (retour arrière, correctif).
5. Taux de reprise (deployment rework rate) : part des déploiements non planifiés, faits pour réparer un incident en prod. C'est la cinquième, ajoutée en 2024.

Le temps de rétablissement mesure les pannes causées par un déploiement, pas une coupure d'électricité chez l'hébergeur.

## Le défi (20 minutes)

1. Fabrique l'historique de démonstration de Quiche & Clic :
   ```bash
   ./fabrique-historique-demo.sh /tmp/quiche-demo
   ```
2. Calcule les 5 métriques :
   ```bash
   python3 metriques_dora.py --repo /tmp/quiche-demo --depuis 2026-12-01 --jusqu-a 2026-12-31
   ```
3. Lance-le ensuite sur ton propre dépôt (`--repo /chemin/vers/ton/depot --branche main`).
4. Remplis `TABLEAU-DORA.modele.md` pour ton équipe, avec le chiffre de ce mois et celui du mois dernier.

Le script n'a besoin que de Python 3 et de git. Il ne modifie rien.

## Les hypothèses du script (à adapter)

- Un commit sur la branche principale, en suivant le premier parent, compte comme un déploiement. C'est vrai à Quiche & Clic depuis la case 22 : le serveur applique `main` toutes les 15 minutes. Si tu déploies à la main ou par release, compte plutôt les tags, ou les lignes de journal de ton outil de déploiement.
- Un déploiement de réparation a un message qui commence par `revert`, `hotfix` ou `fix(prod)`. Sans convention de nommage, la métrique 5 est fausse. C'est le vrai travail de cette case : se mettre d'accord sur ce qu'est une réparation.
- Un déploiement est compté en échec s'il est suivi d'une réparation dans les 24 heures. La fenêtre se règle dans `FENETRE_ECHEC`.
- Le délai de livraison part de la date d'écriture du commit (date d'auteur), pas de l'ouverture de la merge request.

Ces chiffres ne servent qu'à comparer ton équipe à elle-même dans le temps. Pas à classer les gens, pas à comparer deux équipes qui ne font pas le même métier. Le jour où un chiffre DORA entre dans l'entretien annuel de quelqu'un, il commence à mentir.

## L'IA en renfort

Donne à une IA la sortie de `git log --first-parent --format='%ci %s' main` sur un mois et demande-lui de classer chaque commit en planifié ou réparation. C'est utile pour un historique sans convention de nommage.

La limite : elle devine à partir d'un message de commit. « Correction typo » est-il une réparation en prod ou une coquille corrigée avant que quiconque la voie ? Elle ne peut pas le savoir. Vérifie son classement à la main sur les cas douteux, et pose la convention pour la suite.

## Pour aller plus loin

- Branche le script sur le collecteur textfile de la case 15 pour suivre les 5 chiffres dans Grafana.
- Relie le taux d'échec aux post-mortems de la case 13 : chaque déploiement raté devrait en avoir un.
- La solution est dans [`solution/`](solution/).
