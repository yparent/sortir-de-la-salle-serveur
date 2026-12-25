# Case 25 : Nico, leader tech

25 décembre, 9 h. Nico ouvre son téléphone pour la première fois depuis deux jours. Pas un appel de l'astreinte, pas une alerte Telegram. Un seul message, de Hubert, envoyé la veille à 23 h 12 : « Meilleur 24 décembre de l'histoire de la boîte. On ne ferme pas. Joyeux Noël. »

Le 24, le rush est passé sans lui. C'était le contrat signé au Black Friday.

Il reste une case. Pas d'outil à installer cette fois. Juste deux pages à écrire, parce qu'un leader tech ne se contente pas de réparer : il décide où l'équipe va.

## Le défi (30 minutes)

### 1. Le bilan honnête (10 min)

Remplis [`BILAN-25-CASES.modele.md`](BILAN-25-CASES.modele.md). Pour chaque case : faite, à moitié, pas faite, ou pas utile chez toi. Pas de note, pas de score sur 25.

La colonne qui compte est la dernière : « Si je pars 3 semaines demain, ça tient ? ».

### 2. La feuille de route 2027 sur une page (20 min)

Remplis [`FEUILLE-DE-ROUTE-2027.modele.md`](FEUILLE-DE-ROUTE-2027.modele.md). Une page, pas plus. Si elle déborde, tu n'as pas encore choisi.

Elle contient :
- 3 paris pour l'année, pas 10 ;
- 1 chose que tu arrêtes ;
- 1 chose que tu refuses, avec la raison (comme l'ADR Kubernetes de la case 21) ;
- les chiffres DORA de la case 24 comme point de départ ;
- le nom de la personne qui peut te remplacer, et ce qu'il lui manque.

Critère de réussite : quelqu'un de ta direction qui ne connaît rien à l'infra la lit en 3 minutes et sait ce que tu vas faire, pourquoi, et comment il verra que ça avance.

## L'IA en renfort

Colle ton bilan et ton brouillon de feuille de route, et demande à une IA de jouer ton patron sceptique : « Pose-moi les 5 questions qui me mettraient en difficulté en comité de direction. » Ça prépare bien la vraie réunion.

La limite : elle ne connaît ni ton budget, ni ton patron, ni l'historique de la boîte. Ses questions sont génériques. Les priorités, c'est toi qui les tranches. Une feuille de route écrite par une IA se reconnaît à ses 10 priorités qui ont toutes l'air importantes.

## Ce que les 25 cases ont changé

| Avant le Black Friday | Le 25 décembre |
|---|---|
| Personne ne sait ce qui tourne | Inventaire (01), tout dans Git (02) |
| Mot de passe root sur un post-it | Clés SSH, secrets chiffrés (04, 08) |
| Sauvegardes jamais testées | Restauration prouvée (05) |
| Nico est le seul à savoir | Runbooks, astreinte partagée (06, 19) |
| Déploiement à la main un dimanche soir | Pipeline, GitOps (10, 22) |
| Josiane voit les pannes avant le monitoring | Alertes sur ce que vit le client (14, 16) |
| « Je pense qu'on tiendra » | Plafond mesuré à plus de 150 fois le pic (18) |
| « On fait mieux ? » « Je crois » | Cinq chiffres DORA (24) |

## Et maintenant

- Poste ta feuille de route (ou juste tes 3 paris) avec `#SortirDeLaSalleServeur`.
- Le dépôt reste ouvert. Les Discussions aussi.
- La solution, c'est-à-dire la feuille de route de Nico, est dans [`solution/`](solution/).
