# Case 03 · Le script qu'on ose relancer

Durée : 25 minutes

## L'histoire

Nico relance son script de déploiement une deuxième fois.
Le fichier de config fait maintenant deux fois sa taille.
La boutique affiche chaque quiche en double. Kévin trouve ça vendeur.

## Le défi

Lancer le script de Nico deux fois, constater les dégâts, puis le réécrire pour que la deuxième exécution ne change rien.

## Préparer le terrain

Sur ta VM de test, jamais ailleurs :

```bash
git clone https://github.com/yparent/sortir-de-la-salle-serveur.git
cd sortir-de-la-salle-serveur/cases/03-script-idempotent
```

La boutique déployée est `quiche-app`, à la racine du dépôt. Elle n'a besoin que de `python3`.

## Les étapes

1. Lis `deploy-avant.sh`. Repère tout ce qui va mal se passer au deuxième lancement avant même de le lancer.

2. Lance-le deux fois :

   ```bash
   sudo bash deploy-avant.sh
   sudo bash deploy-avant.sh
   ```

3. Constate :

   ```bash
   cat /etc/quiche/quiche.env                          # les lignes en double
   curl -s http://127.0.0.1:8000/api/produits           # 10 quiches au lieu de 5
   curl -s http://127.0.0.1:8000/ | grep -c "<li>"      # pareil, côté vitrine
   ```

   Et le script t'a quand même affiché « Déploiement terminé ! ».

4. Réécris-le dans un fichier `deploy.sh`. Les outils de base :

   | Au lieu de | Utilise | Pourquoi |
   | --- | --- | --- |
   | rien en tête de script | `set -euo pipefail` | le script s'arrête à la première erreur au lieu de continuer à l'aveugle |
   | `mkdir /opt/quiche` | `install -d -m 755 /opt/quiche` | ne râle pas si le dossier existe, et fixe les droits |
   | `useradd quiche` | `id quiche \|\| useradd ...` | on ne crée que ce qui manque |
   | `echo "X=1" >> fichier` | `grep -qxF "X=1" fichier \|\| echo "X=1" >> fichier` | la ligne n'est ajoutée qu'une fois |
   | `cp` | `cmp -s` puis `install -m 644` | on ne copie que si le fichier a changé, avec les bons droits |
   | `seed` à chaque fois | seed seulement si la table est vide | les données ne se dupliquent pas |
   | `systemctl restart` à chaque fois | restart seulement si quelque chose a changé | pas de coupure inutile |
   | `echo "Déploiement terminé !"` | `curl -fsS http://127.0.0.1:8000/health` | on prouve que ça marche au lieu de l'affirmer |

5. Repars d'un état propre, puis lance ton `deploy.sh` deux fois :

   ```bash
   sudo systemctl disable --now quiche-app
   sudo rm -rf /opt/quiche /etc/quiche /var/lib/quiche /etc/systemd/system/quiche-app.service
   sudo bash deploy.sh
   sudo bash deploy.sh
   ```

## Critère de réussite

- La deuxième exécution ne modifie rien : même config, même nombre de produits, pas de redémarrage.
- `/etc/quiche/quiche.env` contient exactement 3 lignes.
- `/api/produits` renvoie 5 quiches.
- Le script échoue avec un message clair si la boutique ne répond pas sur `/health`.

## L'IA en renfort

Colle `deploy-avant.sh` dans un assistant IA et demande :

> Qu'est-ce qui casse dans ce script s'il est lancé deux fois de suite, ou s'il s'arrête au milieu ? Liste chaque ligne en cause et explique pourquoi.

Elle est très bonne à ça.
Sa limite : ne lui fais pas tout réécrire d'un coup. Corrige ligne par ligne, et comprends chaque correction. Sinon tu ne sauras plus maintenir ton propre script.

## La prise de hauteur

Automatiser, ça sert à obtenir le même résultat à chaque fois. La vitesse vient après.
Un script qu'on n'ose pas relancer, c'est une bombe avec un cron.

## Partage

Poste ta deuxième exécution, celle qui ne change rien, avec `#SortirDeLaSalleServeur`.

La solution de Nico est dans [solution/](solution/). Elle compte ses changements : 11 au premier passage, 0 au second.

Demain, case 04 : le mot de passe root sur un post-it, sous le clavier de Nico. Depuis 2019.
