# Case 23 · L'IA de garde, en laisse

Durée : 30 minutes.

## L'histoire

Mercredi midi, Kévin a une idée pour les fêtes :

> Le prestataire ne connaît pas notre serveur. Pourquoi on ne donne pas le mot de passe root à une IA ? Elle répare toute seule pendant que Nico mange la bûche.

L'idée n'est pas complètement idiote. Une IA lit 3 000 lignes de log en dix secondes, et elle connaît mieux les messages d'erreur de SQLite que le prestataire. Mais elle peut aussi se tromper avec beaucoup d'assurance, et une commande inventée lancée en root, c'est une panne de plus.

La réponse de Nico : oui à l'IA, non au root. Elle aura les yeux, pas les mains.

## Le défi

Mettre en place un agent IA de diagnostic qui :

- **voit** : l'état du serveur, les alertes, le journal ;
- **ne peut rien toucher** : garanti par les droits Linux, pas par une phrase dans un prompt ;
- **ne fait pas fuiter** : IP des clients, e-mails, clés et mots de passe sont masqués avant de partir vers l'IA ;
- **propose, mais ne décide pas** : hypothèses, commandes de vérification, et « action humaine à décider ».

## Les étapes

1. **Crée le compte en lecture seule** (5 min).

   ```bash
   cd cases/23-agent-ia-lecture-seule
   sudo bash creer-compte-diag.sh
   ```

   Le compte `diag-ia` est dans le groupe `systemd-journal` : il lit tout le journal, sans pouvoir l'effacer. Il n'a pas `sudo`, et surtout pas le groupe `docker` : être dans le groupe docker, c'est être root sans le dire.

2. **Vérifie qu'il ne peut rien casser** (5 min). C'est la partie la plus importante :

   ```bash
   sudo -u diag-ia touch /etc/test                       # refusé
   sudo -u diag-ia systemctl restart quiche-app          # refusé
   sudo -u diag-ia journalctl --vacuum-time=1s           # refusé
   sudo -u diag-ia docker ps                             # refusé
   ```

   Si une seule de ces commandes passe, l'agent n'est pas en lecture seule.

3. **Collecte et regarde ce qui partirait** (5 min).

   ```bash
   sudo -u diag-ia collecte-diag 30 > diag.md
   less diag.md
   ```

   Machine, services, alertes Prometheus et Alertmanager, dernier déploiement GitOps, erreurs du journal. Les IP publiques, les e-mails, les jetons, les clés et les mots de passe sont remplacés par `[masqué]`. Relis quand même : un masquage automatique rate toujours quelque chose.

4. **Donne le tout à ton IA** (10 min), avec le prompt de `PROMPT-DIAGNOSTIC.md`, et une question : « La boutique répond lentement depuis 20 minutes, pourquoi ? ».

   Avec un agent IA en ligne de commande, lance-le **sous le compte `diag-ia`** (`sudo -u diag-ia -i`). Il pourra alors lancer lui-même des commandes de vérification : avec ce compte, aucune ne peut modifier le serveur.

5. **Juge la réponse** (5 min). Les faits cités sont-ils dans `diag.md` ? Les commandes proposées sont-elles en lecture seule ? Une hypothèse sort-elle de nulle part ?

## La règle

La sécurité d'un agent IA ne se règle pas dans son prompt. « Tu ne dois rien modifier » est une consigne, pas une barrière : un modèle peut l'oublier, mal la comprendre, ou être manipulé par un texte qu'il lit dans un log.

La barrière, ce sont les droits du compte qui exécute ses commandes. Si le compte ne peut pas écrire, l'agent ne peut pas écrire, quoi qu'il décide.

## L'IA en renfort

Cette fois, l'IA est le sujet. Utilise-la pour attaquer ton propre montage :

```
Voici le script creer-compte-diag.sh et les groupes du compte diag-ia.
Joue un attaquant qui contrôle ce compte. Que peut-il lire qu'il ne devrait pas ?
Peut-il modifier quoi que ce soit, directement ou par un détour (groupe, socket, fichier accessible en écriture) ?
```

La limite : elle ne voit pas ton serveur réel. Elle te donnera des pistes, la vérification avec `sudo -u diag-ia` reste ton travail.

## Et les données ?

Le diagnostic part chez un fournisseur d'IA. Avant de l'utiliser en vrai :

- vérifie ce que ton offre fait des données envoyées (conservation, entraînement) ;
- préfère une offre professionnelle avec un engagement écrit, ou un modèle qui tourne chez toi ;
- garde le masquage, et relis ce qui part.

## Pour aller plus loin

- Demain, case 24 : le rush de Noël, et les 5 chiffres qui disent si une équipe tech va bien.

La solution est dans `solution/`.
