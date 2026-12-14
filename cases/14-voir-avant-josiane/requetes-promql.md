# Cinq requêtes PromQL pour commencer

À coller dans l'onglet Query de Prometheus. Clique sur Graph pour voir la courbe.

## 1. Le remplissage des disques, en %

```promql
(1 - node_filesystem_avail_bytes{fstype!~"tmpfs|devtmpfs|overlay|squashfs|ramfs"}
   / node_filesystem_size_bytes{fstype!~"tmpfs|devtmpfs|overlay|squashfs|ramfs"}) * 100
```

## 2. Dans combien d'heures le disque sera plein, au rythme des 6 dernières heures

```promql
node_filesystem_avail_bytes{mountpoint="/"}
  / -deriv(node_filesystem_avail_bytes{mountpoint="/"}[6h]) / 3600
```

Un résultat négatif veut dire que le disque se vide : bonne nouvelle.

## 3. Le CPU utilisé, en %

```promql
100 - avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100
```

## 4. La mémoire vraiment disponible, en Go

```promql
node_memory_MemAvailable_bytes / 1e9
```

`MemAvailable`, pas `MemFree` : Linux utilise la mémoire libre comme cache, `MemFree` a toujours l'air catastrophique.

## 5. Depuis quand le serveur tourne, en jours

```promql
(time() - node_boot_time_seconds) / 86400
```

Si le chiffre dépasse 200, demande-toi quand tu as appliqué les mises à jour du noyau pour la dernière fois.
