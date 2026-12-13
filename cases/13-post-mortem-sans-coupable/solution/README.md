# Solution de la case 13

Le post-mortem complet est dans `POSTMORTEM-2026-12-12-disque-plein.md`.

## La réponse de Nico à Hubert

> Personne en particulier. Il y a quatre trous qui se sont alignés : l'ancienne sauvegarde jamais éteinte, mes tests Docker sur le serveur de prod, aucune alerte sur le disque, et une panne qui ne se voyait pas depuis la page d'accueil. Le premier trou, c'est moi qui l'avais repéré et pas bouché. Le post-mortem est prêt, il y a six actions avec des dates. Tu veux le relire avec Josiane à 14h ?

Hubert voulait un nom. Il a eu une liste d'actions avec des dates, et Nico qui assume sa part en premier. C'est ce qui rend la discussion possible.

## Pourquoi pas un coupable

Si Hubert avait désigné Nico :

- Nico aurait retiré backup.sh, et c'est tout.
- Personne n'aurait parlé des tests Docker sur la prod, ni de l'absence d'alerte, ni de la panne invisible depuis la page d'accueil.
- La prochaine fois, Nico aurait mis plus de temps à prévenir, le temps de réparer en silence.

Le facteur « une personne a oublié » est presque toujours vrai et presque jamais utile. La bonne question est : qu'est-ce qui aurait rendu l'oubli impossible ? Ici, une ligne « ce qu'on retire » dans chaque changement.

## Les pièges

- **La cause racine unique.** On s'arrête au premier pourquoi satisfaisant (« backup.sh remplissait le disque »). Le disque aurait fini plein de toute façon avec les images Docker.
- **Le pourquoi qui finit sur une personne.** « Pourquoi backup.sh tournait encore ? Parce que Nico a oublié. » On continue : pourquoi c'était possible d'oublier ?
- **Les actions sans date.** « Améliorer la supervision » n'est pas une action. « Alerte disque à 80 % avant le 16 décembre, Nico » en est une.
- **Le post-mortem que personne ne relit.** Une relecture par Josiane a repéré qu'elle faisait déjà de la supervision sans le savoir. C'est une info.
- **Les adjectifs dans la chronologie.** « Bêtement », « encore », « évidemment » : chaque adjectif est un reproche déguisé.

## Le script chronologie.sh

Il rassemble, pour une fenêtre de temps :

- les logs de quiche-app ;
- les exécutions de cron ;
- les messages du noyau ;
- l'état actuel des disques et les plus gros dossiers.

Il ne remplace pas les témoins : l'appel de Josiane à 9h50 n'est dans aucun log.
