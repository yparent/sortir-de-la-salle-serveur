# Solution · deploy.sh, la version qu'on ose relancer

```bash
sudo bash deploy.sh
```

## Premier passage, sur une VM vierge

```
Déploiement de Quiche & Clic
  modifié : utilisateur quiche
  modifié : /opt/quiche/app.py
  modifié : /opt/quiche/schema.sql
  modifié : /opt/quiche/seed.sql
  modifié : /etc/quiche/quiche.env (QUICHE_PORT=8000)
  modifié : /etc/quiche/quiche.env (QUICHE_DB=/var/lib/quiche/quiche.db)
  modifié : /etc/quiche/quiche.env (QUICHE_BANNIERE="Livraison en 24h partout en Lorraine")
  modifié : catalogue inséré
  modifié : /etc/systemd/system/quiche-app.service
  modifié : service activé au démarrage
  modifié : service redémarré
Boutique en ligne. Changements effectués : 11
```

## Deuxième passage

```
Déploiement de Quiche & Clic
Boutique en ligne. Changements effectués : 0
```

C'est tout l'objectif de la case. Zéro.

## Ce que Nico a changé

- `set -euo pipefail` en tête : à la première erreur, le script s'arrête.
- Chaque action vérifie d'abord l'état : l'utilisateur existe-t-il, le fichier est-il différent, la ligne est-elle déjà là, la table est-elle vide.
- Le service ne redémarre que si le code, la config ou l'unité ont changé.
- La fin du script teste `/health`. Si la boutique ne répond pas, il le dit et sort en erreur.
- Il compte ses changements. Un déploiement qui affiche 0 changement, c'est la preuve qu'il est idempotent.

## Ce qu'il n'a pas réglé

Le schéma laisse toujours plusieurs produits porter le même nom. Une contrainte `UNIQUE` sur `produits.nom` protégerait aussi la base contre un humain qui relance le seed à la main.

Et ce script fait déjà en bash ce qu'Ansible fera bien mieux à la case 07 : vérifier l'état, ne changer que le nécessaire, compter les changements. Tu viens de comprendre pourquoi les outils de gestion de configuration existent.
