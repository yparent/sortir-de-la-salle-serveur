# Solution de la case 14

Fichiers :

- `compose.yaml` : node_exporter 1.12.1 et Prometheus 3.13.5 (LTS), sur 127.0.0.1 uniquement ;
- `prometheus.yml` : les deux cibles ;
- `alertes.yml` : trois alertes ;
- `tests-alertes.yml` : les tests promtool des alertes.

## Ce que Nico a vu en lançant la pile

Le disque de QUICHE-PROD-01 était à 64 % après le ménage de samedi. La requête 2 de `requetes-promql.md` répondait : plein dans 290 heures. Le dump de backup.sh n'était plus là, mais les images Docker continuaient d'arriver. L'action « ne plus construire d'images sur la prod » du post-mortem est devenue urgente.

## Les deux alertes disque

`DisqueBientotPlein` est l'alerte que tout le monde écrit. Elle a deux défauts :

- sur un disque de 2 To, 80 % laissent 400 Go libres, rien d'urgent ;
- sur un disque qui se remplit vite, elle sonne trop tard.

`DisquePleinDans24h` regarde la pente, pas le niveau. `predict_linear` prolonge la courbe des 6 dernières heures et dit où elle sera dans 24 heures. Si c'est sous zéro, on a moins d'une journée.

Le test `tests-alertes.yml` rejoue un scénario proche du 12 décembre : 79 % utilisés, 1 Go perdu par heure. Le seuil des 80 % ne dit rien. `DisquePleinDans24h` sonne au bout de 40 minutes.

Les deux sont utiles : la pente pour l'urgence, le seuil pour les remplissages lents qu'on laisse filer.

## Les choix de sécurité

- `--web.listen-address=127.0.0.1:...` sur les deux. Par défaut, node_exporter écoute sur toutes les interfaces : n'importe qui sur internet pourrait lire la liste de tes disques, de tes interfaces réseau et la version de ton noyau.
- `network_mode: host` pour que node_exporter voie les vraies interfaces réseau de la machine, et pour que Prometheus le joigne sur 127.0.0.1.
- `/:/host:ro` : node_exporter lit le système de fichiers de l'hôte en lecture seule.
- `pid: host` : pour voir les processus de la machine, pas ceux du conteneur.

## Les pièges

- **Oublier le filtre `fstype`.** Sans lui, tu reçois des alertes sur des points de montage en mémoire ou des couches Docker.
- **`for:` trop court.** Une alerte sans `for:` sonne au moindre pic. 10 minutes pour le seuil, 30 minutes pour la pente.
- **Prometheus sur la même machine que ce qu'il surveille.** Si QUICHE-PROD-01 tombe, Prometheus tombe avec lui et personne n'est prévenu. Pour la boutique, c'est acceptable ce soir. La case 16 ajoute une sonde extérieure.
- **`rslave` qui fait planter le conteneur** dans certains environnements (« path / is mounted on / but it is not a shared or slave mount »). Sur une VM normale avec systemd, ça n'arrive pas. Si ça t'arrive, retire `,rslave` du volume.
