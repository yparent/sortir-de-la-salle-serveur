# Case 09 · Solution : l'image de Quiche & Clic, propre.
#
# Construction, depuis la racine du dépôt :
#   docker build -f cases/09-une-image-propre/solution/Dockerfile -t quiche:apres .
# Lancement, avec les secrets fournis au démarrage et jamais dans l'image :
#   docker run -d --name quiche -p 8000:8000 -v quiche-data:/data --env-file quiche.env quiche:apres

# Étage 1 : on vérifie que l'appli démarre avant de construire l'image finale.
# Si ce test échoue, le build s'arrête. Rien de cet étage n'arrive dans l'image finale.
FROM python:3.13.18-slim-trixie AS test
WORKDIR /src
COPY quiche-app/app.py quiche-app/schema.sql quiche-app/seed.sql ./
RUN python -m py_compile app.py \
 && QUICHE_DB=/tmp/test.db python app.py init-db \
 && QUICHE_DB=/tmp/test.db python app.py seed \
 && test "$(QUICHE_DB=/tmp/test.db python app.py count)" = "5"

# Étage 2 : l'image qui part en prod. Seulement le nécessaire.
FROM python:3.13.18-slim-trixie

RUN groupadd --system --gid 10001 quiche \
 && useradd --system --uid 10001 --gid 10001 --home-dir /data --shell /usr/sbin/nologin quiche \
 && install -d -o quiche -g quiche -m 750 /data

WORKDIR /opt/quiche
COPY --from=test /src/app.py /src/schema.sql /src/seed.sql ./
COPY --chmod=755 cases/09-une-image-propre/solution/entrypoint.sh /usr/local/bin/quiche-entrypoint

ENV QUICHE_BIND=0.0.0.0 \
    QUICHE_PORT=8000 \
    QUICHE_DB=/data/quiche.db \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

# Utilisateur numérique : Kubernetes peut vérifier qu'il n'est pas root (runAsNonRoot).
USER 10001:10001
VOLUME /data
EXPOSE 8000

# Le serveur tourne en PID 1 : il ignore SIGTERM, et docker stop attendrait 10 s avant de le tuer.
# Python sait traiter SIGINT (Ctrl+C) : on demande à Docker d'envoyer celui-là.
STOPSIGNAL SIGINT

# Pas de curl dans l'image : le test de santé passe par Python, déjà présent.
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD ["python3", "-c", "import urllib.request, sys; sys.exit(0 if urllib.request.urlopen('http://127.0.0.1:8000/health', timeout=2).status == 200 else 1)"]

ENTRYPOINT ["/usr/local/bin/quiche-entrypoint"]
