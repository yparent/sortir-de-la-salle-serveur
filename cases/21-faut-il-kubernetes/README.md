# Case 21 · Faut-il Kubernetes ?

Durée : 20 minutes. Pas de terminal : c'est une décision, pas une installation.

## L'histoire

Lundi matin, Kévin revient d'un salon e-commerce, un tote bag plein de goodies :

> Les Quiches du Coin sont passés sur Kubernetes. Il paraît que c'est l'avenir. On fait quand ?

Hubert se tourne vers Nico. Kévin ne sait pas ce qu'est Kubernetes. Hubert non plus. Mais les deux ont compris qu'on était en retard.

Nico pourrait dire oui : ce serait un super projet, et une belle ligne sur son CV. Il pourrait dire non, parce qu'il n'a pas le temps. Aucune de ces deux raisons n'est la bonne.

## Le défi

Prendre la décision correctement, et l'écrire.

Une décision d'architecture qui n'est pas écrite sera rediscutée à chaque salon où Kévin ira. Une décision écrite, avec ses raisons et les conditions qui la feraient changer, se relit en deux minutes.

Le format : un ADR (Architecture Decision Record). Une page, un modèle simple, rangé dans le repo à côté du code.

## Les étapes

1. **Liste ce que Kubernetes t'apporterait** (5 min). Pas en général, chez toi. Pour Quiche & Clic, Nico a fait le tableau de `solution/ADR-0001-pas-de-kubernetes.md`. Presque chaque ligne est déjà couverte par une case précédente.

2. **Liste ce qu'il te coûterait** (5 min). Les nœuds, le plan de contrôle, les mises à jour tous les quelques mois, la supervision du cluster lui-même, le réseau, le stockage persistant. Et surtout : qui saura le réparer un dimanche ? À la case 19, la réponse était déjà « Nico ou un prestataire ».

3. **Écris les conditions qui feraient changer la décision** (5 min). C'est la partie la plus importante. Pas « jamais », mais « pas tant que ». Avec des seuils que tu peux mesurer.

4. **Remplis l'ADR** (5 min) avec `ADR.modele.md`, et range-le dans `docs/adr/` de ton repo.

## La grille de Nico

Kubernetes devient intéressant quand plusieurs de ces cases sont cochées :

- [ ] Plusieurs équipes déploient plusieurs services, plusieurs fois par jour.
- [ ] Un serveur ne suffit plus, et il en faut plusieurs qui se partagent la charge.
- [ ] La disponibilité exigée ne tolère pas la perte d'une machine (pas de « on redémarre le serveur »).
- [ ] Il y a au moins deux personnes capables d'opérer un cluster, astreinte comprise.
- [ ] Les services changent de taille selon la charge, souvent, et automatiquement.

Pour Quiche & Clic : zéro case cochée. Une appli, une personne, une marge de x150 mesurée à la case 18.

## L'IA en renfort

Pose la question à une IA, tu auras souvent un « oui, avec quelques précautions ». Les données sur lesquelles elle a appris sont pleines d'articles sur Kubernetes, beaucoup moins de PME pour qui un serveur et un `docker compose` suffisent.

Force-la à argumenter contre :

```
Je suis seul à gérer une boutique en ligne : une appli Python, une base SQLite,
un serveur, une marge de charge de x150 mesurée. Joue l'architecte sceptique :
donne-moi les 5 meilleures raisons de NE PAS passer à Kubernetes,
puis les 3 signaux précis qui me feraient changer d'avis.
```

La limite : elle ne connaît ni ton équipe, ni ton budget, ni ce que ton patron est prêt à payer en astreinte. La grille, c'est toi qui la remplis.

## Pour aller plus loin

- Si tu veux apprendre Kubernetes (et c'est une très bonne idée pour ta carrière), fais-le sur un cluster de test, pas sur la prod de ta PME.
- Demain, case 22 : on garde les avantages qu'on enviait à Kubernetes (la prod décrite dans Git et déployée toute seule), sans Kubernetes.

La solution est dans `solution/`.
