# Case 14 · Voir avant Josiane

Durée : 30 minutes.

## L'histoire

Dans le post-mortem d'hier, une ligne a fait rire tout le monde sauf Nico :

> Vu en premier par : Josiane, en regardant le tableau des commandes.

Le disque était à 81 % le 1er décembre. Il a mis onze jours à se remplir. Onze jours pendant lesquels une simple courbe aurait suffi.

Josiane est très bien comme supervision. Mais elle part en vacances le 24.

## Le défi

Installer Prometheus et node_exporter sur la VM de la boutique, et écrire deux alertes disque :

- une alerte simple : plus de 80 % utilisés ;
- une alerte plus maligne : au rythme actuel, le disque sera plein dans moins de 24 h.

C'est la deuxième qui aurait sauvé le samedi de Nico.

Ce soir les alertes s'affichent dans Prometheus. Mercredi (case 16), elles iront sonner quelque part.

## Prérequis

- Docker et Docker Compose, installés à la case 09.
- 300 Mo de disque libre (ironique, oui).

## Les étapes

1. **Lance la pile** (5 min).

   ```bash
   cd cases/14-voir-avant-josiane/squelette
   docker compose up -d
   docker compose ps
   ```

   Les deux conteneurs n'écoutent que sur 127.0.0.1. Rien n'est ouvert sur internet. Pour voir l'interface depuis ton poste, passe par SSH (case 04) :

   ```bash
   ssh -L 9090:127.0.0.1:9090 ta-vm
   ```

   Puis ouvre http://localhost:9090.

2. **Branche node_exporter** (5 min). TODO 1 dans `prometheus.yml`.

   ```bash
   docker compose restart prometheus
   ```

   Dans Status > Target health, les deux cibles doivent être UP.

3. **Pose tes premières questions** (10 min). Onglet Query, essaie les requêtes de `requetes-promql.md`. La première te donne le remplissage de tes disques en pourcentage.

4. **Écris les alertes** (10 min). TODO 2 et 3 dans `alertes.yml`. Vérifie la syntaxe avant de recharger :

   ```bash
   docker run --rm -v "$PWD:/etc/prometheus" --entrypoint promtool \
     quay.io/prometheus/prometheus:v3.13.5 check config /etc/prometheus/prometheus.yml
   docker compose restart prometheus
   ```

   L'onglet Alerts doit montrer tes trois règles.

5. **Teste sans remplir ton disque.** Le fichier `solution/tests-alertes.yml` simule un disque qui se remplit et vérifie que les alertes sonnent au bon moment :

   ```bash
   cd ../solution
   docker run --rm -v "$PWD:/w" -w /w --entrypoint promtool \
     quay.io/prometheus/prometheus:v3.13.5 test rules tests-alertes.yml
   ```

   Copie tes alertes dans `solution/alertes.yml` pour tester les tiennes.

## Pourquoi pas la toute dernière version ?

Prometheus sort une version toutes les six semaines environ, et chacune n'est corrigée que jusqu'à la suivante. La 3.13 est une version LTS, corrigée jusqu'à fin juillet 2027. Pour un serveur que tu veux oublier, c'est le bon choix. Vérifie la version à jour sur https://prometheus.io/download/ avant de déployer.

## L'IA en renfort

PromQL, c'est là que l'IA aide le plus :

```
Écris une requête PromQL qui donne le pourcentage d'espace
disque utilisé par point de montage, avec node_exporter,
en excluant tmpfs et overlay. Explique chaque partie.
```

La limite : l'IA invente souvent des noms de métriques qui n'existent pas, ou des noms d'anciennes versions (`node_filesystem_free` au lieu de `node_filesystem_free_bytes`). Vérifie toujours dans l'onglet Query, l'autocomplétion te dira si la métrique existe chez toi. Et ne lui fais pas choisir tes seuils : 80 %, c'est toi qui sais si ça a du sens pour ton disque.

## Pour aller plus loin

- Un deuxième serveur ? Installe node_exporter dessus et ajoute une cible. Prometheus va chercher les métriques, ce n'est pas le serveur qui les envoie.
- Demain, case 15 : un tableau de bord que Hubert comprend, avec le nombre de commandes et pas seulement le CPU.

La solution est dans `solution/`.
