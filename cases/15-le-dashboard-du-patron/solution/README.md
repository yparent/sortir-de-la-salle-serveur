# Solution de la case 15

![Le tableau de bord de Quiche & Clic](capture-dashboard.png)

La capture vient d'une machine de test : le disque à 93 % n'est pas celui de QUICHE-PROD-01.

## Fichiers

- `../metriques_boutique.py` : lit la base en lecture seule, écrit `quiche.prom` ;
- `systemd/quiche-metriques.service` et `.timer` : le lance toutes les minutes sous l'utilisateur `quiche` ;
- `compose.yaml` : node_exporter (avec le textfile collector), Prometheus 3.13.5, Grafana 13.4.0 ;
- `grafana/provisioning/` : la source de données Prometheus et le chargement automatique du tableau ;
- `grafana/dashboards/quiche-patron.json` : le tableau de bord, 8 panneaux ;
- `env.example` : le mot de passe admin de Grafana, à copier en `.env` (jamais commité).

## Ce qu'Hubert a demandé

Nico lui a posé la question de l'étape 1. Réponse d'Hubert :

> Combien on a vendu, combien ça fait, et si c'est mieux que la semaine dernière. Et la XXL, elle part ?

D'où les panneaux 1, 2, 3 et le classement par produit. Le panneau « Dernière commande il y a » vient du post-mortem de la case 13. Le panneau « Ces chiffres sont-ils à jour ? » vient de Nico, qui ne voulait pas qu'Hubert prenne des décisions sur des chiffres figés.

## Les métriques

| Métrique | Type | Ce que c'est |
| --- | --- | --- |
| `quiche_commandes_aujourdhui{produit}` | gauge | quiches vendues depuis minuit, par produit |
| `quiche_chiffre_affaires_aujourdhui_euros` | gauge | chiffre TTC depuis minuit |
| `quiche_commandes_meme_heure_semaine_derniere` | gauge | il y a 7 jours, de minuit à la même heure |
| `quiche_commandes_total` | counter | toutes les commandes depuis le début |
| `quiche_derniere_commande_timestamp_seconds` | gauge | heure de la dernière commande |
| `quiche_metriques_generees_timestamp_seconds` | gauge | dernière exécution réussie du script |

On exporte un horodatage plutôt que « il y a X minutes ». Prometheus fait la soustraction avec `time()`, et la valeur reste juste même si le script prend du retard.

## Les pièges

- **Minuit en UTC.** SQLite enregistre `datetime('now')` en UTC. Sans conversion, la journée d'Hubert commencerait à 1h du matin en hiver et 2h en été. Le script calcule minuit à Paris, puis le convertit en UTC avant d'interroger la base.
- **Écrire le fichier directement.** node_exporter peut lire un fichier à moitié écrit et publier n'importe quoi. Le script écrit un fichier temporaire dans le même dossier puis le renomme, ce qui est atomique.
- **Soustraire deux métriques qui n'ont pas les mêmes labels.** `sum(a) - b` ne renvoie rien si `b` a des labels (`instance`, `job`). Il faut `sum(a) - sum(b)`. Nico a eu un panneau vide pendant dix minutes à cause de ça.
- **Le textfile collector avec `--path.rootfs`.** Le chemin du dossier textfile n'est pas préfixé automatiquement. Avec le disque de la machine monté sur `/host`, il faut écrire `/host/var/lib/node_exporter/textfile`.
- **Les labels à forte cardinalité.** Un label `produit` avec 5 quiches, très bien. Un label `client` ou `commande_id`, jamais : chaque valeur crée une série, et Prometheus finit par saturer.
- **`increase()` sur peu de points.** Juste après l'installation, la courbe « Commandes par heure » peut afficher un pic bizarre : Prometheus extrapole tant qu'il n'a pas une heure de données. Elle se calme ensuite.
