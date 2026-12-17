# Case 17 · Tous les logs, une seule fenêtre

Durée : 30 minutes.

## L'histoire

Mercredi, 11h04. Premier vrai message de l'alerte de la case 16, sur le téléphone de Nico :

> La boutique échoue sur 4 % des tests depuis 30 min. À regarder dans la journée.

L'alerte dit quand. Elle ne dit pas pourquoi.

Nico se connecte et tape `journalctl -u quiche-app`. 41 000 lignes depuis ce matin. Il fait défiler, il essaie des `grep`, il ouvre un deuxième terminal pour le journal de SSH, un troisième pour celui du noyau. Vingt minutes plus tard, il a un doute sur une adresse IP qui revient souvent, sans pouvoir le prouver.

Et il se rend compte d'un autre problème : si le serveur avait planté, ces logs seraient partis avec lui.

## Le défi

Rassembler tous les logs de la machine au même endroit, les interroger en une requête, et les mettre à côté des courbes de Prometheus dans Grafana.

- **Loki** stocke les logs. Il n'indexe que quelques labels (le service, le niveau), pas le contenu des lignes. C'est ce qui le rend léger.
- **Alloy** lit le journal systemd et envoie les lignes à Loki. Il remplace Promtail, en fin de vie depuis le 2 mars 2026. Si tu as encore un Promtail quelque part, `alloy convert` traduit sa configuration.

## Les étapes

1. **Lance la pile** (5 min).

   ```bash
   cd cases/17-tous-les-logs/solution
   cp ../../16-l-alerte-qui-ne-reveille-pas/solution/secrets/telegram_token secrets/   # si tu les as
   cp ../../16-l-alerte-qui-ne-reveille-pas/solution/secrets/healthchecks_url secrets/
   cp env.example .env   # ou reprends celui de la case 15
   docker compose up -d
   ```

   Vérifie qu'Alloy lit bien le journal :

   ```bash
   ssh -L 3000:127.0.0.1:3000 -L 12345:127.0.0.1:12345 ta-vm
   ```

   http://localhost:12345 affiche le graphe des composants d'Alloy. Tout doit être vert.

2. **Garde le journal sur disque** (2 min). Sur certaines installations, journald ne garde les logs qu'en mémoire et tout disparaît au redémarrage :

   ```bash
   ls /var/log/journal   # vide ou absent ?
   sudo mkdir -p /var/log/journal && sudo systemctl restart systemd-journald
   ```

3. **Pose tes premières questions** (15 min). Dans Grafana, menu Explore, source Loki. Essaie les six requêtes de `requetes-logql.md`. La troisième, c'est celle qui a donné la réponse à Nico en deux minutes.

4. **Ouvre le tableau « Quiche & Clic : les logs »** (3 min). Il est chargé automatiquement, à côté de celui d'Hubert.

5. **Regarde ce qu'Alloy a jeté** (5 min). Les sondes de la case 16 appellent la boutique toutes les 15 secondes. Ça fait 11 520 lignes par jour qui ne racontent rien. Alloy les supprime avant l'envoi :

   ```bash
   curl -s 127.0.0.1:12345/metrics | grep loki_process_dropped_lines_total
   ```

## Ce que Nico a trouvé

La requête 3 sur la dernière heure : une seule adresse représentait 87 % des appels à la boutique, 30 requêtes par seconde sur `/api/produits`. Un robot de comparateur de prix qui aspirait le catalogue en boucle. Nico a bloqué l'adresse sur le pare-feu en attendant mieux, et l'alerte s'est tue.

Vingt minutes de `grep` contre deux minutes de LogQL.

## L'IA en renfort

LogQL ressemble à PromQL, mais pas tout à fait. L'IA est utile pour écrire les expressions régulières qui découpent tes lignes :

```
Voici trois lignes de log de mon application :
<colle trois vraies lignes>
Écris une requête LogQL qui compte les requêtes par adresse IP
et par code HTTP sur la dernière heure, avec le parser regexp.
```

Les limites :

- Elle confond souvent LogQL et PromQL, ou invente des fonctions. Teste dans Explore, l'erreur est immédiate.
- Ne colle jamais des logs bruts dans une IA en ligne sans les avoir relus : adresses IP de clients, e-mails, jetons dans des URL. Les logs, c'est souvent là que traînent les données personnelles.

## Pour aller plus loin

- Le compactor de Loki applique la rétention de 30 jours. Sans `retention_enabled: true`, il ne supprime rien et le disque se remplit. On a déjà donné, le 12 décembre.
- Les logs restent sur la même machine que l'appli. Pour survivre à la perte du serveur, il faudrait un Loki ailleurs. C'est la même limite que Prometheus à la case 14.
- Demain, case 18 : on fait tomber la boutique exprès, avec k6, pour savoir combien de clients elle encaisse avant le rush de Noël.

La solution est dans `solution/`.
