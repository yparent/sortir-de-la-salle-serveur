# Solution de la case 20

## Fichiers

- `Caddyfile` : deux sites, HTTPS automatique, compression, en-têtes de sécurité, `/api/stats` bloqué ;
- `compose.yaml` : Caddy 2.11.9, logs vers le journal systemd ;
- `env.example` : le domaine et l'e-mail pour Let's Encrypt, à copier en `.env` ;
- `config.alloy` : la config de la case 17, avec un label `container` en plus.

## Ce qui change dans les cases précédentes

### Prometheus (case 14 et suivantes)

Ajoute ce job dans `prometheus.yml` :

```yaml
  - job_name: caddy
    static_configs:
      - targets: ["127.0.0.1:2019"]
```

Tu obtiens `caddy_http_requests_total`, les durées de réponse, les codes HTTP, vus depuis la porte d'entrée.

### Grafana (case 15 et suivantes)

```yaml
      GF_SERVER_ROOT_URL: https://stats.boutique.ton-domaine/
      GF_SECURITY_COOKIE_SECURE: "true"
```

Sans `ROOT_URL`, Grafana fabrique des liens en http://127.0.0.1:3000 et la connexion boucle.

### Les logs (case 17)

Depuis que Caddy est devant, la boutique voit toutes les requêtes venir de 127.0.0.1. La requête « qui appelle la boutique » de la case 17 ne montre plus qu'une seule IP. La vraie adresse des clients est dans les logs de Caddy.

Remplace `config.alloy` par celui de ce dossier (une règle en plus : le label `container`), puis dans Grafana :

```logql
topk(10,
  sum by (request_client_ip) (
    count_over_time({container="caddy"} | json | request_client_ip != "" [1h])
  )
)
```

Le parser `json` aplatit le JSON de Caddy : `request.client_ip` devient `request_client_ip`.

## Ce que Nico a montré à Hubert

Le 5 janvier, après le gel. Le jour même, Hubert ouvre https://stats.boutique… sur son téléphone, avec un compte Viewer. Il voit les quiches vendues, le chiffre du jour, l'écart avec la semaine dernière. Personne n'a eu à lui expliquer ce qu'est un tunnel SSH.

## Les pièges

- **Perdre le volume `/data`.** Il contient les certificats et le compte ACME. Sans lui, Caddy redemande tout à chaque redémarrage. Let's Encrypt limite le nombre de certificats identiques par semaine : au bout de quelques redémarrages, tu es bloqué plusieurs jours.
- **Tester directement contre Let's Encrypt en production.** Utilise l'environnement de test (`acme_ca` staging) le temps de mettre au point.
- **Laisser l'appli exposée à côté de Caddy.** Si la boutique écoute encore sur 0.0.0.0:8000, on peut contourner Caddy, ses en-têtes et son blocage de `/api/stats`. Seuls 80 et 443 doivent être ouverts.
- **Le DNS qui ne pointe pas encore.** Let's Encrypt doit pouvoir joindre ta VM par son nom sur le port 80 ou 443. Pas de DNS, pas de certificat. `docker logs caddy` le dit clairement.
- **Les IP dans les logs de l'appli.** Elles sont toutes à 127.0.0.1 maintenant. Si un jour l'appli a besoin de la vraie IP, Caddy l'envoie dans l'en-tête `X-Forwarded-For`, et l'appli doit faire confiance à cet en-tête seulement quand il vient de 127.0.0.1.
- **Faire une exception au gel pour soi-même.** Hubert voulait le tableau de bord pour Noël. Nico a dit le 5 janvier, comme pour la promo de Kévin à la case 12.
