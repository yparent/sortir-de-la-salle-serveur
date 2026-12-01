# Prérequis

Tu as besoin d'un terrain de jeu que tu as le droit de casser. Jamais une prod qui n'est pas la tienne.

## Le minimum

- Une VM Linux : Debian 12 ou 13, ou Ubuntu LTS récente. 2 vCPU, 2 Go de RAM, 20 Go de disque suffisent.
- Un accès SSH à cette VM avec un utilisateur qui peut faire `sudo`.
- Git installé sur ton poste et un compte GitHub ou GitLab.
- 15 à 30 minutes par jour.

## Trois façons d'avoir ta VM

| Option | Coût | Pour qui |
| --- | --- | --- |
| Multipass ou VirtualBox sur ton poste | Gratuit | Tu veux tout garder en local |
| Un VPS chez un hébergeur (OVHcloud, Hetzner, Scaleway...) | Quelques euros par mois | Tu veux une machine joignable comme une vraie prod |
| Ton homelab Proxmox | Déjà payé | Tu en as un, profites-en |

Exemple avec Multipass :

```bash
multipass launch --name quiche-prod-01 --cpus 2 --memory 2G --disk 20G
multipass shell quiche-prod-01
```

## Pour les cases qui arrivent

Pas besoin de tout installer aujourd'hui. Chaque case liste ce qu'il faut. À partir de la case 3, tu déploieras la boutique fictive `quiche-app`, fournie dans ce dépôt.

## Les règles

- Pas de données réelles de clients ou d'employeur dans tes essais.
- Rien de sensible envoyé à une IA externe : ni IP publiques, ni noms de clients, ni secrets.
- Si tu bloques, ouvre une Discussion. Quelqu'un a sûrement bloqué au même endroit.
