# Solution de la case 17

![Le tableau de bord des logs](capture-logs.png)

La capture vient d'une machine de test, avec des lignes injectées pour l'exemple (adresses 203.0.113.42 et 198.51.100.7, réservées à la documentation).

## Fichiers

- `compose.yaml` : la pile des cases 14 à 16, plus Loki 3.7.11 et Alloy 1.23.0 ;
- `loki.yml` : Loki en un seul processus, stockage sur disque, rétention 30 jours ;
- `config.alloy` : lecture du journal systemd, filtrage des sondes, envoi à Loki ;
- `grafana/provisioning/datasources/loki.yml` : la source Loki dans Grafana ;
- `grafana/dashboards/quiche-logs.json` : erreurs, appelants, journal de la boutique, SSH refusés ;
- le reste vient des cases 15 et 16, sans changement.

## Les choix

- **Deux labels seulement : `unit` et `level`** (plus `job` et `serveur`, fixes). Chaque combinaison de labels crée un flux dans Loki. Avec un label `ip`, chaque visiteur créerait un flux, et Loki s'écroulerait. L'IP, le chemin et le code HTTP sont extraits au moment de la requête avec `regexp`.
- **Les sondes de blackbox sont jetées par Alloy**, avant l'envoi. On ne paie pas le stockage de lignes qu'on ne lira jamais. Le compteur `loki_process_dropped_lines_total{reason="sondes_blackbox"}` dit combien.
- **Alloy lit le journal systemd, pas des fichiers.** Sur une Debian ou une Ubuntu récente, tout passe par journald : la boutique, SSH, sudo, cron, le noyau. Une seule source, et pas de rotation de fichiers à gérer.
- **Tout écoute sur 127.0.0.1** : Loki (3100 et 9096), Alloy (12345).

## Les pièges

- **Le journal en mémoire.** Si `/var/log/journal` n'existe pas, journald garde tout dans `/run` et perd tout au redémarrage. C'est justement après un redémarrage qu'on a besoin des logs d'avant.
- **Loki qui ne se répond pas à lui-même.** Avec `network_mode: host` et une écoute sur 127.0.0.1, Loki s'annonce par défaut sur l'adresse de `docker0`. Ses composants internes n'arrivent plus à se parler et les requêtes restent bloquées. La ligne `frontend.address: 127.0.0.1` règle ça. Nico a perdu un quart d'heure là-dessus.
- **La rétention qui ne fait rien.** `retention_period` seul ne supprime aucun log. Il faut aussi `compactor.retention_enabled: true`.
- **Les labels à forte cardinalité.** Le piège numéro un de Loki. Si tu te demandes « je mets ça en label ? », la réponse est presque toujours non.
- **Les heures.** La boutique écrit ses horodatages en UTC dans la ligne. Grafana affiche l'heure de réception en heure de Paris. Les deux colonnes ont une heure d'écart en hiver : c'est normal.
