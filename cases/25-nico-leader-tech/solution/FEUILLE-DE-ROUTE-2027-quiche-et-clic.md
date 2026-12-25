# Feuille de route tech 2027 : Quiche & Clic

Auteur : Nico. Relue par : Hubert et Josiane. Date : 4 janvier 2027.

## D'où on part

Décembre 2026 : 17 mises en prod, 52 min du commit à la prod, 1 déploiement raté (la Quiche XXL à 2,49 €) réparé en 38 min. Le 24 décembre, plus grosse journée de l'histoire de la boîte, est passé sans appel d'astreinte.
Incident de l'année : Black Friday, 3 heures de panne parce que personne ne savait ce qui tournait.

## Les 3 paris de l'année

| Pari | Pourquoi (en langage direction) | Comment on saura que c'est fait | Échéance |
|---|---|---|---|
| 1. Mettre QUICHE-PROD-01 à la retraite. Le nouveau serveur est reconstruit depuis le code (cases 07 et 11), sans copier l'ancien. | Le serveur a 1 400 jours sans redémarrage. S'il meurt, on perd la boutique le temps d'en racheter un. | Un serveur neuf sert la boutique. L'ancien est éteint pendant une semaine, sans que personne ne le remarque. | Avant la fête des mères |
| 2. Une deuxième personne sait déployer, restaurer et répondre à une alerte seule. | Aujourd'hui, si Nico est malade une semaine en plein rush, l'astreinte tient grâce au prestataire, pas grâce à nous. | En août, Nico part 3 semaines sans ordinateur. Rien ne casse et personne ne l'appelle. | Août 2027 |
| 3. Une restauration complète testée chaque mois, dans un deuxième site, en moins d'une heure. | Une sauvegarde qu'on n'a jamais restaurée n'est qu'un espoir. Josiane a besoin des commandes pour la compta. | Un compte rendu de restauration par mois, avec la durée, dans le dossier partagé. | Dès février, puis chaque mois |

## Ce qu'on arrête

Les modifications faites à la main sur le serveur. Depuis la case 22, tout passe par Git. Une modification manuelle est écrasée dans les 15 minutes et crée un écart dans les alertes. On arrête de se le permettre, même « juste pour tester ».

## Ce qu'on refuse, et pourquoi

Kubernetes, voir [ADR-0001](../../21-faut-il-kubernetes/solution/ADR-0001-pas-de-kubernetes.md). Une seule application et un seul serveur actif, avec une marge de plus de 150 fois le pic mesuré (case 18) : ça ne justifie pas la complexité. On rouvrira la question si on dépasse trois applications ou si on embauche une équipe de développeurs.

## Qui peut me remplacer

Personne aujourd'hui. Le prestataire d'astreinte sait redémarrer et lire les runbooks, mais pas déployer une évolution ni restaurer la base.
Plan : prendre un ou une alternante en septembre. D'ici là, le prestataire fait une restauration accompagnée par trimestre.

## Ce dont j'ai besoin

- Un deuxième serveur chez un autre hébergeur, pour les restaurations et le secours.
- Le budget d'un alternant ou d'une alternante à partir de septembre.
- Une demi-journée par mois bloquée dans mon agenda pour la restauration, sans réunion.

## Point d'étape

Le premier lundi de chaque trimestre, 30 minutes avec Hubert et Josiane. On regarde les 5 chiffres DORA et l'avancée des 3 paris. Premier point : lundi 5 avril 2027.
