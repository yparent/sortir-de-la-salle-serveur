# Case 16 · L'alerte qui ne réveille pas pour rien

Durée : 30 minutes.

## L'histoire

Lundi, Nico a branché ses alertes sur son téléphone, toutes, sans filtre.

Lundi soir, 23h14 : « Disque à 81 % ». 23h29 : pareil. 23h44 : pareil. À 2h, le CPU a fait un pic pendant la sauvegarde : deux messages de plus. À 6h, Nico a coupé les notifications.

Mardi, il a découvert que la boutique avait répondu en erreur pendant 4 minutes à 4h du matin. Le message était là, noyé au milieu des 31 autres.

Une alerte qui sonne pour rien, ce n'est pas seulement pénible : c'est ce qui fait rater la vraie.

## Le défi

Mettre en place des alertes qui respectent trois règles :

1. **Elles mesurent ce que vit le client**, pas ce que vit le serveur. La boutique répond-elle ? Les clients commandent-ils ?
2. **Elles réveillent seulement si ça ne peut pas attendre le matin.** Le reste attend 8h.
3. **Le silence veut dire que tout va bien.** Si le système d'alerte lui-même tombe, quelqu'un doit le savoir.

## Les briques

- **blackbox_exporter** teste la boutique comme un client : il appelle `/health` et `/api/produits` toutes les 15 secondes.
- **Un objectif de disponibilité (SLO)** : 99,5 % des tests réussis sur 30 jours. Ça laisse un budget de 3 h 36 de panne par mois. On n'alerte pas sur chaque échec, on alerte quand on brûle ce budget trop vite.
- **Alertmanager** décide qui prévenir, quand, et regroupe les messages.
- **Un veilleur** : une alerte qui sonne en permanence et part vers un service extérieur. Le jour où elle n'arrive plus, c'est le service extérieur qui prévient.

## Prérequis

- La pile des cases 14 et 15.
- Un compte Telegram (ou adapte le récepteur : Alertmanager sait aussi parler à Discord, Slack, Teams, l'e-mail...).
- Un compte gratuit sur un service de « dead man's switch », par exemple healthchecks.io.

## Les étapes

1. **Crée ton bot Telegram** (5 min).
   Dans Telegram, parle à @BotFather, commande `/newbot`. Il te donne un token. Envoie un message à ton bot, puis récupère ton `chat_id` :

   ```bash
   curl -s "https://api.telegram.org/bot<TON_TOKEN>/getUpdates" | grep -o '"chat":{"id":[0-9-]*'
   ```

2. **Crée le veilleur extérieur** (5 min).
   Sur healthchecks.io, crée un check avec une période de 5 minutes et une marge de 5 minutes. Branche ses notifications sur ton téléphone. Copie l'URL de ping.

3. **Range les secrets** (2 min). Jamais dans `alertmanager.yml` :

   ```bash
   cd cases/16-l-alerte-qui-ne-reveille-pas/solution
   echo "LE_TOKEN" > secrets/telegram_token
   echo "L_URL_DE_PING" > secrets/healthchecks_url
   chmod 600 secrets/telegram_token secrets/healthchecks_url
   ```

   Puis mets ton `chat_id` dans `alertmanager.yml`.

4. **Lance la pile** (3 min).

   ```bash
   cp env.example .env   # si tu ne l'as pas déjà fait à la case 15
   docker compose up -d
   ```

   Dans Prometheus, Status > Target health : les deux sondes `boutique-*` doivent être UP. Sur healthchecks.io, le check doit passer au vert dans les deux minutes.

5. **Vérifie les alertes sans attendre une panne** (5 min).

   ```bash
   docker run --rm -v "$PWD:/w" -w /w --entrypoint promtool \
     quay.io/prometheus/prometheus:v3.13.5 test rules tests-alertes.yml
   ```

   Les tests rejouent une panne franche, un hoquet, une dégradation lente et le 12 décembre.

6. **Provoque une vraie panne** (10 min). Sur ta VM de test, pas en prod :

   ```bash
   sudo systemctl stop quiche-app
   ```

   Au bout de 2 à 3 minutes, tu dois recevoir un seul message Telegram. Relance l'appli : un message « résolu » arrive.

7. **Coupe Alertmanager** et attends 10 minutes : c'est healthchecks.io qui doit te prévenir.

## Pourquoi /health ne suffit pas

Le 12 décembre, `/health` répondait « ok ». Il ne fait qu'une lecture dans la base, et la lecture marchait. C'est l'écriture qui échouait.

La sonde vérifie ce qui est facile à vérifier. L'alerte `PasDeCommandeDepuis2h`, branchée sur les métriques de la case 15, vérifie ce qui compte : est-ce qu'on vend. Elle ne sonne qu'aux heures d'ouverture, du lundi au samedi de 9h à 19h. Un dimanche à 3h du matin sans commande, c'est normal.

## L'IA en renfort

Les règles d'Alertmanager (routes, regroupements, inhibitions) sont difficiles à relire. Demande à une IA de te les expliquer, puis de jouer des scénarios :

```
Voici mon alertmanager.yml et mes règles d'alerte.
Il est 3h du matin, un dimanche. Le disque passe à 82 %
et la boutique répond en erreur depuis 10 minutes.
Quels messages je reçois, à quelle heure, sur quel canal ?
```

La limite : elle se trompe souvent sur l'ordre des routes (la première qui correspond gagne) et sur les fuseaux horaires. Vérifie ce qu'elle dit avec `amtool` :

```bash
docker run --rm -v "$PWD:/etc/alertmanager" --entrypoint amtool \
  quay.io/prometheus/alertmanager:v0.35.1 config routes test \
  --config.file=/etc/alertmanager/alertmanager.yml --verify.receivers= \
  alertname=DisqueBientotPlein gravite=avertissement
```

## Le vote de la case 20

Dimanche 20 décembre, c'est vous qui choisissez le sujet :

- **A** : Vault ou OpenBao, un vrai coffre à secrets ;
- **B** : Caddy en reverse proxy, HTTPS automatique devant la boutique et Grafana ;
- **C** : WireGuard, un VPN pour ne plus exposer SSH du tout.

Vote en commentaire du post LinkedIn de la case 16. Résultat annoncé samedi.

## Pour aller plus loin

- Le chapitre « Alerting on SLOs » du Site Reliability Workbook de Google, gratuit sur sre.google, explique d'où viennent les seuils 14,4 et 6.
- Demain, case 17 : les logs. Le jour où l'alerte sonne, il faut savoir pourquoi.

La solution est dans `solution/`.
