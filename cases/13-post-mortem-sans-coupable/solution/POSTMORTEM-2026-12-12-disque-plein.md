# Post-mortem : commandes impossibles pendant 53 minutes, disque plein

- Date de l'incident : samedi 12 décembre 2026
- Rédigé par : Nico
- Relu par : Josiane, Hubert
- Statut : validé, actions en cours

## Résumé

Samedi matin, de 9h12 à 10h05, les clients voyaient la boutique mais ne pouvaient plus commander. Le disque du serveur était plein, la base de données ne pouvait plus rien écrire. On l'a su par Josiane, pas par une alerte.

## Impact

- Durée : 53 minutes, de 9h12 à 10h05.
- Ce qui ne marchait plus : la validation des commandes (erreur 500). Le catalogue s'affichait normalement, ce qui a retardé la détection.
- Pour qui : tous les clients du site.
- Chiffres connus : 0 commande pendant 53 minutes. Le samedi précédent, sur le même créneau, il y en avait eu 14. Le nombre de clients qui ont abandonné est inconnu : on ne mesure pas les paniers abandonnés.

## Chronologie

| Heure | Ce qui s'est passé | Source |
| --- | --- | --- |
| ven. 2h00 | backup.sh écrit son dump quotidien dans /backup. Disque à 98 %. | crontab root, df |
| ven. 15h40 | Nico reconstruit l'image Docker pour la case 11. Une image de plus sur le disque. | historique bash |
| sam. 2h00 | backup.sh écrit un nouveau dump. Disque à 99 %. | crontab root |
| sam. 9h12 | Première erreur `database or disk is full` dans les logs de quiche-app. | journalctl |
| sam. 9h12 à 9h50 | 31 tentatives de commande, toutes en erreur 500. | journalctl |
| sam. 9h50 | Josiane appelle Nico : aucune commande depuis l'ouverture. | téléphone |
| sam. 9h54 | Nico se connecte et cherche d'abord dans le code et les logs applicatifs. | terminal |
| sam. 9h58 | `df -h` : / à 100 %. | terminal |
| sam. 10h02 | `docker image prune` libère 11 Go. | terminal |
| sam. 10h05 | Première commande validée. | journalctl |
| sam. 10h30 | Nico vérifie que la base n'est pas corrompue (`PRAGMA integrity_check` : ok). | terminal |

## Détection

- Vu en premier par : Josiane, en regardant le tableau des commandes.
- Délai : 38 minutes après la première erreur.
- Ce qui aurait dû le voir : une alerte sur l'espace disque, et une alerte sur le taux d'erreur de `/api/commandes`. Aucune des deux n'existe.

## Facteurs contributifs

1. **L'ancienne sauvegarde tournait toujours.**
   - Pourquoi : quand restic a été mis en place (case 05), on a ajouté la nouvelle sauvegarde sans retirer backup.sh.
   - Pourquoi : il n'y a pas de liste de ce qu'on doit retirer quand on remplace un outil. L'inventaire de la case 01 l'avait repéré, avec la mention « à traiter case 05 », mais la case 05 traitait la nouvelle sauvegarde, pas l'ancienne.
   - Pourquoi : backup.sh ne supprime jamais ses anciens dumps.

2. **Les images Docker s'accumulaient sur le disque de production.**
   - Pourquoi : les tests des cases 09 à 11 ont été faits directement sur QUICHE-PROD-01, faute d'autre machine.
   - Pourquoi : il n'y a pas de nettoyage automatique des images inutilisées.

3. **Rien ne surveillait l'espace disque.**
   - Pourquoi : il n'y a aucune supervision sur le serveur. L'inventaire du 1er décembre indiquait 81 %, personne n'a regardé depuis.

4. **La panne était partielle.**
   - Pourquoi : le site s'affichait, seule l'écriture échouait. Un test qui charge la page d'accueil aurait dit que tout allait bien. Le smoke test de la case 10 ne tourne qu'au moment du déploiement.

## Ce qui a bien marché

- Josiane a appelé au lieu d'attendre. Sans elle, on l'aurait su lundi.
- Le runbook de la case 06 avait le numéro de Nico en première ligne.
- La base est sortie intacte : SQLite refuse d'écrire plutôt que d'écrire à moitié.

## Ce qui a été difficile

- Nico a d'abord cherché un bug dans le code. Il a mis 4 minutes à penser au disque.
- Il ne savait pas quoi supprimer en sécurité. Il a hésité sur /backup (et s'il fallait en restaurer un ?) avant de choisir les images Docker.

## Actions

| Action | Responsable | Date | Statut |
| --- | --- | --- | --- |
| Retirer backup.sh de la crontab root, archiver les dumps hors du serveur puis les supprimer | Nico | 14 déc. | fait |
| Ajouter une ligne « ce qu'on retire » à chaque case du chantier | Nico | 14 déc. | fait |
| Ne plus construire d'images sur QUICHE-PROD-01, la CI s'en charge | Nico | 15 déc. | en cours |
| Alerte disque à 80 % et alerte sur les erreurs 500 de `/api/commandes` | Nico | 16 déc. (cases 14 et 16) | à faire |
| Ajouter « disque plein » au runbook, avec ce qu'on peut supprimer sans risque | Nico, relu par Josiane | 17 déc. | à faire |
| Mesurer les paniers abandonnés | Kévin | après le gel, 5 janv. | à faire |

## Ce que j'ai appris

- Nico : j'avais noté backup.sh dans l'inventaire et je ne l'ai pas retiré. Remplacer un outil, ça veut aussi dire éteindre l'ancien, et je ne l'avais écrit nulle part.
- Josiane : je regarde le tableau des commandes tous les matins. Je ne savais pas que c'était de la supervision.
- Hubert : j'ai demandé qui. La bonne question était comment.
