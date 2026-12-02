# Solution · Le dépôt infra-quiche de Nico

## L'arborescence

```
infra-quiche/                 (dépôt PRIVÉ)
├── .gitignore                premier fichier du premier commit
├── INVENTAIRE.md             repris de la case 01
└── quiche-prod-01/
    ├── nginx/
    │   ├── nginx.conf
    │   └── sites-available/
    │       └── quiche-et-clic.conf
    ├── systemd/
    │   ├── quiche-app.service
    │   └── sync-stock.service
    └── cron/
        ├── root.crontab
        ├── nico.crontab
        └── cron.d/
            └── export-compta
```

## Ce que le script a trouvé

```
quiche-prod-01/cron/root.crontab:3:0 2 * * * PGPASSWORD=Quiche2019! pg_dump quiche > /backup/quiche.sql
```

Un mot de passe en clair dans la crontab de root. Depuis 2019.
Nico l'a retiré de la crontab versionnée et l'a remplacé par un fichier `~/.pgpass` en droits 600, hors du dépôt.
Le mot de passe sera changé et chiffré à la case 08.

## Le git log de Nico

```
a3f9c12 Sauvegarde : mot de passe sorti de la crontab, passage par .pgpass
7be0d44 nginx : timeout porté à 60 s, le paiement expirait au Black Friday
19c2e8a État réel de la prod au 2 décembre
```

## Bons et mauvais messages de commit

| Mauvais | Pourquoi c'est mauvais | Bon |
| --- | --- | --- |
| `fix` | Fix de quoi ? Pourquoi ? | `nginx : timeout porté à 60 s, le paiement expirait au Black Friday` |
| `modif conf` | Le diff montre déjà la modif | `Sauvegarde : mot de passe sorti de la crontab, passage par .pgpass` |
| `wip` | Personne ne saura jamais ce qui était en cours | `sync-stock : passage de 5 à 10 min, le fournisseur limite les appels` |

La règle : le diff dit ce qui a changé. Le message dit pourquoi.

## Ce que Nico répond à Josiane maintenant

```bash
git log --since="yesterday" --oneline
```

Une ligne, une date, une raison. Plus de « je crois ».
