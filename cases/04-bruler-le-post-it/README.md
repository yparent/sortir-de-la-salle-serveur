# Case 04 · Brûler le post-it

Durée : 25 minutes

## L'histoire

Le mot de passe root de QUICHE-PROD-01 est sur un post-it, sous le clavier de Nico. Depuis 2019.
Tout le monde le sait. Le stagiaire de l'été dernier aussi.

## Le défi

Se connecter uniquement par clé, interdire root et les mots de passe, et vérifier que la configuration appliquée est bien celle que tu crois.

## La règle d'or avant de commencer

Garde une session SSH ouverte pendant toute la case. Tu testes chaque changement depuis une deuxième session. Si la deuxième échoue, la première te sauve.

Sur une VM locale, garde aussi un accès console (Multipass, VirtualBox, console web de ton hébergeur).

## Les étapes

1. Sur ton poste, crée une clé si tu n'en as pas :

   ```bash
   ssh-keygen -t ed25519 -C "ton.nom@poste"
   ```

2. Envoie la clé publique sur le serveur, pour ton utilisateur (pas root) :

   ```bash
   ssh-copy-id ton-user@ta-vm
   ```

3. Vérifie depuis une nouvelle session que la connexion par clé marche, sans mot de passe demandé. Vérifie aussi que ton utilisateur peut faire `sudo`. Sinon, tu vas te fermer la porte.

4. Pose le fichier de durcissement fourni :

   ```bash
   sudo install -m 644 00-quiche-durcissement.conf /etc/ssh/sshd_config.d/
   ```

5. Vérifie avant de recharger. Le script lit la configuration réellement appliquée avec `sshd -T` :

   ```bash
   sudo bash verif-ssh.sh
   ```

6. Tout est OK ? Recharge le service :

   ```bash
   sudo systemctl reload ssh || sudo systemctl restart ssh
   ```

7. Depuis une troisième session, teste la clé, puis le refus du mot de passe :

   ```bash
   ssh ton-user@ta-vm                                          # doit passer
   ssh -o PubkeyAuthentication=no ton-user@ta-vm               # doit être refusé
   ssh root@ta-vm                                              # doit être refusé
   ```

## Le piège que presque tout le monde rate

sshd garde la **première** valeur qu'il lit pour chaque option, et lit les fichiers de `sshd_config.d/` par ordre alphabétique.

Sur beaucoup d'images cloud Ubuntu, un fichier `50-cloud-init.conf` contient `PasswordAuthentication yes`. Si tu nommes ton fichier `99-durcissement.conf`, ta ligne `PasswordAuthentication no` est ignorée. Ta config a l'air bonne, le mot de passe marche toujours.

C'est pour ça que le fichier fourni s'appelle `00-...`, et que `verif-ssh.sh` lit la config effective au lieu de relire tes fichiers.

## Bonus : le bastion en une ligne

Copie `ssh_config.example` dans `~/.ssh/config` sur ton poste et adapte les noms. Avec `ProxyJump`, `ssh quiche-prod` passe par le bastion tout seul, et le serveur n'a plus besoin d'être exposé directement sur internet.

## Critère de réussite

- `sudo bash verif-ssh.sh` affiche OK partout.
- La connexion par clé fonctionne.
- `ssh -o PubkeyAuthentication=no ...` est refusé.
- `ssh root@...` est refusé.

## L'IA en renfort

Donne la sortie de `sudo sshd -T` à un assistant IA et demande-lui d'auditer ta configuration ligne par ligne, avec les risques de chaque option.

Sa limite : ne lui colle jamais une clé privée, même pour tester. Ni le contenu de `~/.ssh/`.

## La prise de hauteur

Une sécurité qui gêne finit toujours contournée.
Le post-it existait parce que la procédure était pénible. Rends le chemin sûr plus simple que le chemin dangereux : une clé et un `~/.ssh/config` bien fait, c'est plus rapide qu'un mot de passe.

## Partage

Poste ta sortie de `verif-ssh.sh` avec `#SortirDeLaSalleServeur`.

La solution, avec la sortie du piège `50-cloud-init.conf` reproduit, est dans [solution/](solution/).

Demain, case 05 : la Saint-Nicolas. Nico va devoir prouver qu'il sait restaurer sa base.
