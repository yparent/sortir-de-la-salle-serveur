# ADR-0001 : Quiche & Clic reste sur un serveur, sans Kubernetes

- Date : 21 décembre 2026
- Statut : acceptée
- Décideurs : Hubert (gérant), Nico (technique)
- Consultés : Kévin (commercial), Josiane (comptabilité)

## Contexte

Kévin a rapporté d'un salon qu'un concurrent est passé sur Kubernetes, et demande quand on fait pareil.

La situation aujourd'hui :

- une application (quiche-app), une base SQLite, un serveur (QUICHE-PROD-01) ;
- une personne technique, Nico, avec un prestataire pour les congés (case 19) ;
- au pic attendu de l'année (la newsletter du 20 décembre), 3 visiteurs par seconde, pour un plafond mesuré au-dessus de 500 (case 18) ;
- l'infra est déjà décrite en code : Ansible (case 07), image Docker (case 09), pipeline (case 10), OpenTofu (case 11).

## Options étudiées

1. Kubernetes managé chez un hébergeur.
2. Kubernetes léger installé par Nico (k3s ou équivalent) sur un ou plusieurs serveurs.
3. Garder un serveur (systemd, Docker et Docker Compose), et continuer à automatiser autour.

## Décision

Option 3. On garde un serveur, avec les outils qu'on maîtrise déjà.

## Pourquoi

Ce qu'on attend de Kubernetes, et ce qu'on a déjà :

| Ce que Kubernetes apporte | Chez Quiche & Clic aujourd'hui |
| --- | --- |
| Redémarrer une appli qui plante | `Restart=` dans l'unité systemd de la boutique, `restart: unless-stopped` pour les conteneurs (cases 09, 14) |
| Vérifier qu'une appli est en bonne santé | `HEALTHCHECK` Docker (case 09), sondes blackbox (case 16) |
| Décrire l'infra en fichiers | Ansible, Compose, OpenTofu (cases 07, 11) |
| Déployer depuis Git | Pipeline (case 10), et déploiement automatique demain (case 22) |
| Monter en charge automatiquement | Pas nécessaire : marge de x150 mesurée (case 18) |
| Survivre à la perte d'une machine | Non couvert. Mais on peut redéployer sur un nouveau serveur avec OpenTofu et restaurer la sauvegarde (cases 05, 11). Hubert accepte quelques heures d'interruption dans ce cas. |
| Isoler plusieurs équipes et services | Pas nécessaire : une appli, une personne |

La seule vraie différence, c'est la dernière ligne avant « isoler » : survivre à la perte d'une machine sans interruption. Elle demanderait au moins trois machines, une base qui ne soit plus SQLite, et quelqu'un capable d'opérer tout ça la nuit. Pour une boutique de quiches, quelques heures d'interruption une fois tous les deux ou trois ans coûtent moins cher.

## Ce que ça coûte

- Si QUICHE-PROD-01 meurt, la boutique est coupée le temps de recréer un serveur et de restaurer : quelques heures. Ce temps doit être mesuré lors du prochain exercice de restauration.
- Nico n'apprend pas Kubernetes sur la prod. Il l'apprendra sur un cluster de test, sur du temps de formation demandé à Hubert.
- La réponse à Kévin n'est pas « on est à la pointe ». C'est « on dépense là où ça rapporte ».

## On revoit cette décision si

- Une deuxième application doit tourner en production, avec son propre cycle de déploiement.
- La marge mesurée par le test de charge (case 18) descend sous x3.
- Hubert exige que la boutique survive à la perte d'un serveur sans interruption.
- Une deuxième personne technique rejoint l'équipe et l'astreinte.
- Sinon, au plus tard en décembre 2027, avec les chiffres de l'année.
