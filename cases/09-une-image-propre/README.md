# Case 09 · Une image qui ne fait pas honte

Durée : 30 minutes

## L'histoire

L'image Docker de la boutique pèse 1,76 Go. Elle tourne en root.
Elle contient gcc, vim, git, tout l'historique Git du dépôt, et la clé API de paiement en clair.
La boutique, elle, tient en trois fichiers.

## Le défi

Construire l'image de Nico, compter ses problèmes, puis écrire une image propre et la comparer.

## Prérequis

Docker sur ta VM : `sudo apt install docker.io`, ou Docker Engine depuis docs.docker.com.

## Les étapes

1. Depuis la racine du dépôt, construis l'image de Nico :

   ```bash
   docker build -f cases/09-une-image-propre/Dockerfile.avant -t quiche:avant .
   docker images quiche
   ```

2. Fais l'inventaire des dégâts :

   ```bash
   docker inspect quiche:avant --format '{{range .Config.Env}}{{println .}}{{end}}'   # la clé API en clair
   docker history --no-trunc quiche:avant | grep PAIEMENT                              # et dans l'historique
   docker run --rm --entrypoint sh quiche:avant -c 'ls -d /app/.git; id -un'          # .git embarqué, root
   ```

   Un secret passé par `ENV` ou `ARG` reste lisible par quiconque récupère l'image. Même si tu le retires dans une couche suivante.

3. Écris ton `Dockerfile`. La liste de ce qu'il doit faire :

   | Problème chez Nico | Ce que tu fais |
   | --- | --- |
   | `FROM python:3`, 1,64 Go à lui seul | Une image `slim`, avec un tag précis : `python:3.13.18-slim-trixie` |
   | `apt-get install gcc vim curl git` | Rien. L'appli n'a besoin que de Python |
   | `COPY . /app` : tout le dépôt, `.git` compris | Copier les trois fichiers de l'appli, et un `.dockerignore` qui exclut tout le reste |
   | Clé API dans `ENV` | Secrets fournis au démarrage : `docker run --env-file` |
   | Tourne en root | Un utilisateur dédié, avec un UID numérique |
   | Base créée pendant le build | Base dans un volume, créée au premier démarrage |
   | `CMD python app.py serve` | Forme JSON, un `ENTRYPOINT` qui fait `exec` |
   | Aucun test de santé | `HEALTHCHECK` sur `/health` |

4. Construis, lance, vérifie :

   ```bash
   docker build -f cases/09-une-image-propre/Dockerfile -t quiche:apres .
   docker images quiche
   docker run -d --name quiche -p 8000:8000 -v quiche-data:/data quiche:apres
   sleep 35 && docker inspect --format '{{.State.Health.Status}}' quiche
   ```

5. Le test du `docker stop` :

   ```bash
   time docker stop quiche
   ```

   S'il prend 10 secondes, ton processus tourne en PID 1 et ignore SIGTERM : Docker attend, puis le tue. Pour la boutique, `STOPSIGNAL SIGINT` règle le problème, parce que Python sait traiter SIGINT.

## Critère de réussite

- L'image fait moins de 200 Mo.
- `docker inspect` n'affiche aucun secret.
- `docker exec quiche id` n'affiche pas root.
- Le conteneur passe `healthy`.
- `docker stop` prend moins d'une seconde.
- Après un `docker restart`, toujours 5 quiches et les commandes conservées.

## L'IA en renfort

Elle écrit un bon Dockerfile multi-stage en une minute.
Sa limite : vérifie l'image de base qu'elle choisit. Source officielle, tag précis. Jamais `latest` en prod.

Passe ensuite le résultat dans hadolint :

```bash
docker run --rm -i hadolint/hadolint < Dockerfile
```

Il attrape les mauvaises pratiques d'écriture. Mais sur l'image de Nico, il a trouvé 4 remarques, et aucune sur le secret dans `ENV`, le `.git` embarqué ou l'exécution en root. Comme gitleaks hier : un filet, pas une garantie.

## La prise de hauteur

Un conteneur ne range pas le désordre. Il l'emballe, et il l'envoie partout.
Le vrai gain, c'est que la boutique tourne pareil sur le poste de Nico, en test et en prod.

## Partage

Poste ton `docker images quiche` avant et après avec `#SortirDeLaSalleServeur`.

La solution, avec les mesures, est dans [solution/](solution/).

Demain, case 10 : Kévin corrige une faute d'orthographe. La boutique tombe 40 minutes.
