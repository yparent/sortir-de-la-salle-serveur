# quiche-app

La boutique fictive de Quiche & Clic. C'est elle que tu déploies, sauvegardes, surveilles et testes au fil des cases.

Volontairement minuscule : un seul fichier Python, uniquement la bibliothèque standard, une base SQLite. Rien à installer à part `python3`, présent par défaut sur Debian et Ubuntu.

## Lancer en local, pour voir

```bash
python3 app.py init-db
python3 app.py seed
python3 app.py serve
```

Puis, dans un autre terminal :

```bash
curl http://127.0.0.1:8000/health
curl http://127.0.0.1:8000/api/produits
curl -X POST -d '{"produit_id": 1, "quantite": 2}' http://127.0.0.1:8000/api/commandes
```

## Ce que fait la boutique

| Route | Rôle | Sert à la case |
| --- | --- | --- |
| `GET /` | Le catalogue en HTML | 03 |
| `GET /health` | Vérifie que l'appli et la base répondent | 03, 16 |
| `GET /api/produits` | Le catalogue en JSON | 03, 18 |
| `POST /api/commandes` | Passe une commande | 15, 18 |
| `GET /api/stats` | Commandes de la dernière heure | 15 |

## Configuration

Par variables d'environnement, lues depuis `/etc/quiche/quiche.env` une fois installée :

| Variable | Défaut |
| --- | --- |
| `QUICHE_DB` | `./quiche.db` |
| `QUICHE_BIND` | `127.0.0.1` |
| `QUICHE_PORT` | `8000` |
| `QUICHE_BANNIERE` | `Livraison en 24h partout en Lorraine` |

## Le piège

`seed.sql` est un simple `INSERT`. Lancé deux fois, il met chaque quiche en double. Ce n'est pas un bug de l'appli, c'est le sujet de la case 03.
