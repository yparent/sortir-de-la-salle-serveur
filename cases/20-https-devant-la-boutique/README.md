# Case 20 · HTTPS devant la boutique, en 3 lignes

Durée : 30 minutes. La case choisie par vote : merci à tous ceux qui ont voté B.

## L'histoire

Dimanche matin, Hubert, sur son téléphone :

> Le tableau de bord des quiches, je peux le voir d'ici ? Je suis chez ma belle-mère.

Réponse honnête de Nico : non. Grafana écoute sur 127.0.0.1, accessible seulement par un tunnel SSH. Et la boutique elle-même tourne en HTTP simple, sans cadenas, directement exposée sur le port de l'appli.

Il faut une porte d'entrée unique, en HTTPS, qui décide ce qui sort et ce qui reste dedans. C'est le rôle d'un reverse proxy.

## Pourquoi Caddy

Caddy obtient et renouvelle les certificats HTTPS tout seul, avec Let's Encrypt. Pas de certbot, pas de cron de renouvellement, pas de configuration TLS à recopier. Pour mettre une appli derrière HTTPS, il suffit de ceci :

```
boutique.example.fr {
	reverse_proxy 127.0.0.1:8000
}
```

Trois lignes. Le reste du `Caddyfile` de la solution ajoute la compression, des en-têtes de sécurité, des logs, et le site du tableau de bord.

## Attention : on est en période de gel

La politique de la case 12 interdit les changements d'infra du 18 décembre au 3 janvier. Ce soir, tout se fait sur la VM de test. La mise en prod, c'est le 5 janvier.

Nico n'a pas demandé d'exception. Une règle que celui qui l'a écrite contourne à la première occasion ne tient pas longtemps.

## Prérequis

- La VM de test, joignable depuis internet sur les ports 80 et 443 (TCP, et UDP 443 pour HTTP/3).
- Un nom de domaine qui pointe vers son IP, avec deux enregistrements DNS A : `boutique.ton-domaine` et `stats.boutique.ton-domaine`.
  Pas de domaine sous la main ? `boutique.<ip-avec-des-tirets>.sslip.io` pointe automatiquement vers ton IP. Pratique pour un test, mais le domaine est partagé par beaucoup de monde et peut toucher les limites de Let's Encrypt.

## Les étapes

1. **Ouvre le pare-feu** (2 min). Seuls SSH, 80 et 443 doivent être ouverts :

   ```bash
   sudo ufw allow 80/tcp && sudo ufw allow 443/tcp && sudo ufw allow 443/udp
   sudo ufw status
   ```

   Vérifie que la boutique n'écoute plus que sur 127.0.0.1 : `QUICHE_BIND` ne doit pas valoir `0.0.0.0` dans `/etc/quiche/quiche.env`.

2. **Configure et lance Caddy** (5 min).

   ```bash
   cd cases/20-https-devant-la-boutique/solution
   cp env.example .env        # mets ton domaine et ton e-mail
   docker compose up -d
   docker logs -f caddy       # attends "certificate obtained successfully"
   ```

   Pour tes premiers essais, ajoute `acme_ca https://acme-staging-v02.api.letsencrypt.org/directory` dans le bloc global du `Caddyfile`. Les certificats de test ne sont pas reconnus par les navigateurs, mais tu ne risques pas les limites de Let's Encrypt si tu te trompes dix fois. Retire la ligne quand tout marche.

3. **Vérifie** (5 min).

   ```bash
   curl -I http://boutique.ton-domaine          # 308 vers https
   curl -s https://boutique.ton-domaine/api/produits
   curl -s -o /dev/null -w "%{http_code}\n" https://boutique.ton-domaine/api/stats   # 404
   ```

   `/api/stats` existe dans l'appli, mais Caddy refuse de le montrer : le nombre de commandes de la dernière heure n'a rien à faire sur internet.

4. **Ouvre le tableau de bord à Hubert** (10 min). Dans le compose de Grafana (case 15 ou suivantes), ajoute :

   ```yaml
         GF_SERVER_ROOT_URL: https://stats.boutique.ton-domaine/
         GF_SECURITY_COOKIE_SECURE: "true"
   ```

   Relance Grafana, connecte-toi en admin sur https://stats.boutique.ton-domaine, et crée un compte pour Hubert avec le rôle **Viewer**. Il peut regarder, pas modifier.

5. **Branche Caddy sur la supervision** (8 min). Les détails sont dans `solution/README.md` :
   - Prometheus lit les métriques de Caddy sur 127.0.0.1:2019 ;
   - Alloy récupère ses logs, qui contiennent la vraie IP des clients.

## L'IA en renfort

Le Caddyfile est court, et l'IA l'écrit bien :

```
Écris un Caddyfile pour deux sites : boutique.example.fr vers 127.0.0.1:8000,
et stats.boutique.example.fr vers 127.0.0.1:3000. Ajoute la compression,
HSTS, et bloque le chemin /api/stats en 404 sur la boutique.
```

Les limites :

- Elle mélange souvent Caddy 1 et Caddy 2 (`proxy` au lieu de `reverse_proxy`, `tls` partout pour rien). `caddy validate` te le dira.
- Elle ajoute volontiers une limitation de débit par IP, comme si c'était de base. Ce n'est pas le cas : il faut un module tiers et une image Caddy compilée exprès.

## Pour aller plus loin

- Le robot de la case 17 aspire toujours le catalogue ? La limitation de débit par IP existe avec le module `caddy-ratelimit`, à compiler avec `xcaddy`. Et c'est le genre de changement qui attend le 5 janvier.
- Demain, case 21 : faut-il Kubernetes pour Quiche & Clic ?

La solution est dans `solution/`.
