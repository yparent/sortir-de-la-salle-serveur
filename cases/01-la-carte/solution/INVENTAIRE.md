# Inventaire de QUICHE-PROD-01

Date : 2026-12-01
Rédigé par : Nico
OS : Debian 12 (jamais mis à jour vers 13, personne n'a osé)

## Services et ports

| Élément | Type | Port | À quoi ça sert | Qui l'utilise | Si ça tombe |
| --- | --- | --- | --- | --- | --- |
| nginx | service | 80, 443 | Sert la boutique et le back-office | Clients, équipe | Plus de site, plus de ventes |
| quiche-app | service systemd | 8000 (local) | L'appli de la boutique : catalogue, panier, commandes | nginx | Erreur 502 sur tout le site |
| postgresql | service | 5432 (local) | Base des produits, clients et commandes | quiche-app | Plus de commandes. Et Josiane panique. |
| postfix | service | 25 | Mails de confirmation de commande | quiche-app | Les clients ne reçoivent pas leur confirmation et appellent |
| sshd | service | 22 (ouvert sur internet) | Administration | Nico. Et le post-it. | Plus d'accès admin |
| ??? | processus python | 9999 | Aucune idée. Lancé par un utilisateur kevin. | ? | ? |

## Tâches planifiées

| Tâche | Où | Quand | À quoi ça sert | Si ça ne tourne plus |
| --- | --- | --- | --- | --- |
| backup.sh | crontab root | 2h tous les jours | Dump de la base vers /backup | Plus de sauvegarde. Sur le même disque, en plus. |
| certbot.timer | timer systemd | 2 fois par jour | Renouvelle le certificat HTTPS | Le site passe en « non sécurisé » dans 90 jours |
| export-compta.sh | /etc/cron.d | 1er du mois | Export CSV pour Josiane | Josiane vient voir Nico en personne |
| sync-stock.sh | crontab nico | Toutes les 5 min | Synchronise le stock avec le fournisseur | On vend des quiches qu'on n'a plus |

## Disques

| Point de montage | Taille | Utilisé | Ce qu'il contient |
| --- | --- | --- | --- |
| / | 100 Go | 81 % | Tout. Y compris les sauvegardes. |

## Mes angles morts

- Le processus python sur le port 9999 : demander à Kévin.
- sync-stock.sh tourne dans ma crontab personnelle. Si mon compte saute, le stock s'arrête.
- Les sauvegardes sont sur le même disque que la base. Un disque mort, et tout part. À traiter case 05.
- SSH ouvert sur internet avec mot de passe. À traiter case 04.

## Le schéma

```mermaid
flowchart LR
  Client --> nginx
  nginx --> quiche-app
  quiche-app --> postgresql
  quiche-app --> postfix
  sync-stock[sync-stock.sh] --> postgresql
  backup[backup.sh] --> postgresql
  backup --> disque[(Même disque !)]
  compta[export-compta.sh] --> postgresql
```
