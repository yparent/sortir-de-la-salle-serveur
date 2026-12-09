# Solution · L'image propre de Quiche & Clic

```bash
docker build -f cases/09-une-image-propre/solution/Dockerfile -t quiche:apres .
docker run -d --name quiche -p 8000:8000 -v quiche-data:/data --env-file quiche.env quiche:apres
```

## Les mesures

| | Image de Nico | Image propre |
| --- | --- | --- |
| Taille | 1,76 Go | 176 Mo |
| Image de base | `python:3` (1,64 Go) | `python:3.13.18-slim-trixie` (178 Mo) |
| Utilisateur | root | quiche, UID 10001 |
| Clé API dans l'image | oui, visible avec `docker inspect` | non |
| `.git` et autres cases embarqués | oui | non |
| gcc, vim, git | oui | non |
| Test de santé | aucun | `healthy` |
| `docker stop` | 10 s | 0,1 s |
| Remarques hadolint | 4 | 0 |

Mesuré avec Docker 29 le 9 décembre 2026. La taille des images de base bouge à chaque mise à jour : tes chiffres seront proches, pas identiques.

## Les choix, un par un

Le premier étage, `test`, vérifie que l'appli démarre et que le catalogue contient 5 quiches. S'il échoue, le build s'arrête. Rien de cet étage n'arrive dans l'image finale. Pour une appli Python sans dépendances, c'est la seule vraie raison d'avoir deux étages. Avec des dépendances compilées, le premier étage porterait aussi les compilateurs.

`Dockerfile.dockerignore`, placé à côté du Dockerfile, ne s'applique qu'à lui. Il exclut tout, puis autorise les quatre fichiers nécessaires. Ni `.git`, ni les secrets, ni les autres cases n'entrent dans le contexte de build.

`USER 10001:10001` plutôt que `USER quiche` : avec un UID numérique, Kubernetes peut vérifier que le conteneur ne tourne pas en root sans lire `/etc/passwd` de l'image.

La base vit dans le volume `/data`. L'`entrypoint.sh` crée les tables au premier démarrage et n'insère le catalogue que si la base est vide. Après un redémarrage : toujours 5 quiches, et les commandes conservées.

`STOPSIGNAL SIGINT` : le serveur tourne en PID 1. Sans gestionnaire de signal, un PID 1 ignore SIGTERM, et Docker attend 10 secondes avant de le tuer. Python transforme SIGINT en arrêt propre. Arrêt mesuré : 113 ms, code de sortie 0.

Le `HEALTHCHECK` passe par Python, déjà présent dans l'image, plutôt que d'ajouter curl.

## Les secrets

Ils arrivent au démarrage, jamais au build :

```bash
docker run --env-file quiche.env ...
```

Le fichier `quiche.env` est produit par le playbook de la case 08, depuis les secrets chiffrés par sops.
