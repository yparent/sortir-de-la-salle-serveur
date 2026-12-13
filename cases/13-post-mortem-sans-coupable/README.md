# Case 13 · Le post-mortem sans coupable

Durée : 30 minutes.

## L'histoire

Samedi, 9h12. La boutique affiche la page d'accueil, mais plus aucune commande ne passe. Erreur 500 sur `/api/commandes`.

Personne ne s'en rend compte avant 9h50, quand Josiane remarque qu'il n'y a pas eu une seule commande depuis l'ouverture. Nico se connecte : le disque de QUICHE-PROD-01 est plein à 100 %. Il fait de la place, la boutique repart à 10h05.

53 minutes sans commande, un samedi de décembre.

Lundi matin, Hubert entre dans le bureau :

> Bon. C'est la faute de qui ?

Kévin regarde ses chaussures. Nico sait déjà qu'une partie de la réponse, c'est lui.

## Le défi

Écrire le post-mortem de l'incident. Le but n'est pas de trouver qui, c'est de trouver comment le système a laissé faire, et ce qu'on change pour que ça ne se reproduise pas.

Tu peux le faire sur l'incident de Quiche & Clic, ou mieux, sur ta dernière vraie panne.

## Les étapes

1. **Reconstitue la chronologie** (10 min).
   Des faits horodatés, sans adjectif. « 9h12 : première erreur 500 dans les logs », pas « 9h12 : la boutique plante bêtement ».
   Si tu as un serveur, `chronologie.sh` rassemble les logs d'une fenêtre de temps :

   ```bash
   sudo bash chronologie.sh "2026-12-12 08:30" "2026-12-12 10:30" > chronologie.md
   ```

2. **Mesure l'impact** (5 min).
   Durée, ce qui ne marchait plus, pour qui. En chiffres si tu les as, sinon dis que tu ne les as pas.

3. **Cherche les facteurs, au pluriel** (10 min).
   Pour chaque cause, demande pourquoi elle a été possible. Arrête-toi quand la réponse est une chose qu'on peut changer (un outil, une règle, une alerte), pas une personne.
   Il y en a presque toujours plusieurs. Un incident avec une seule cause, c'est un post-mortem pas fini.

4. **Écris les actions** (5 min).
   Chaque action a un responsable et une date. Une action sans date, c'est un vœu.

Le modèle est dans `POSTMORTEM.modele.md`.

## La règle du sans-coupable

On part du principe que chacun a pris la meilleure décision possible avec ce qu'il savait à ce moment-là. Si quelqu'un a fait une erreur, la question devient : qu'est-ce qui lui manquait pour ne pas la faire ?

Ce n'est pas de la gentillesse. Si les gens ont peur d'être désignés, ils cachent les infos, et le prochain post-mortem se fait sans les faits.

Et le premier à écrire ses propres erreurs dans le document, c'est le plus gradé de l'équipe technique. Ici, c'est Nico.

## L'IA en renfort

Donne à une IA ta chronologie et tes notes brutes :

```
Voici la chronologie d'un incident et mes notes.
1. Liste les trous dans la chronologie (moments sans info).
2. Propose des facteurs contributifs, au moins trois,
   en les formulant sur le système, jamais sur une personne.
3. Signale chaque phrase de mes notes qui désigne un coupable.
Ne conclus pas à une cause unique.
```

Les limites :

- Elle va trouver une cause propre et logique très vite. Méfie-toi de la première explication qui colle, vérifie-la dans les logs.
- Elle ne sait pas ce qui s'est dit dans le bureau ni pourquoi telle décision a été prise. Les facteurs humains et d'organisation, c'est toi qui les apportes.
- Avant de coller des logs, retire les adresses IP, les e-mails clients et tout ce qui ressemble à un secret.

## Pour aller plus loin

- Le chapitre « Postmortem Culture: Learning from Failure » du livre Site Reliability Engineering de Google, lisible gratuitement sur sre.google.
- Partage ton post-mortem à des gens hors IT. S'ils ne comprennent pas ce qui s'est passé, réécris le résumé.
- Demain, case 14 : on installe Prometheus pour que la prochaine fois, ce soit une alerte qui prévienne, pas Josiane.

La solution de Nico est dans `solution/`.
