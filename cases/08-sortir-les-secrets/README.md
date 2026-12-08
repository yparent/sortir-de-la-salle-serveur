# Case 08 · Sortir les secrets de Git

Durée : 25 minutes

## L'histoire

Nico fait un `git log -p`.
Le mot de passe de la base est dans le commit du 2 décembre. En clair. Le dépôt est ouvert à toute la boîte, Kévin compris.

Et la boutique va bientôt avoir besoin de deux secrets de plus : le mot de passe SMTP des mails de confirmation, et la clé API du prestataire de paiement.

## Le défi

Versionner les secrets chiffrés, les déchiffrer seulement au moment du déploiement, et bloquer le prochain secret en clair avant qu'il n'entre dans Git.

## Prérequis

- age : `sudo apt install age`
- sops : binaire à télécharger sur https://github.com/getsops/sops/releases (pas de paquet Debian ou Ubuntu)
- La collection Ansible : `ansible-galaxy collection install community.sops`
- gitleaks, pour le bonus : https://github.com/gitleaks/gitleaks/releases

## Les étapes

1. Crée ta clé. sops la cherche à cet endroit par défaut :

   ```bash
   mkdir -p ~/.config/sops/age
   age-keygen -o ~/.config/sops/age/keys.txt
   ```

   La ligne `Public key: age1...` est ta clé publique. Le fichier `keys.txt` contient la clé privée : il ne quitte jamais ta machine, et tu en gardes une copie dans ton coffre de mots de passe.

2. Dans ton dépôt `infra-quiche`, pose les règles de chiffrement :

   ```bash
   cp sops.yaml.example .sops.yaml
   nano .sops.yaml          # colle ta clé publique
   ```

3. Crée le fichier de secrets et chiffre-le **avant** tout `git add` :

   ```bash
   cp secrets.exemple.yaml secrets.yaml
   nano secrets.yaml        # tes vraies valeurs
   sops encrypt -i secrets.yaml
   cat secrets.yaml
   ```

   Les noms des clés restent lisibles. Les valeurs deviennent `ENC[AES256_GCM,...]`. En revue de code, on voit qu'un secret a changé, sans voir lequel.

4. Pour le modifier plus tard : `sops edit secrets.yaml`. Il déchiffre dans ton éditeur et rechiffre à la sauvegarde.

5. Branche-le dans le playbook de la case 07. Une tâche en tête du playbook :

   ```yaml
   pre_tasks:
     - name: Charger les secrets chiffrés
       community.sops.load_vars:
         file: "{{ playbook_dir }}/secrets.yaml"
   ```

   Les variables sont déchiffrées en mémoire, sur la machine qui lance Ansible. Rien n'est écrit en clair, ni sur ton disque ni dans Git.

6. Le mot de passe déjà commité le 2 décembre ? Il est grillé. Change-le.
   Réécrire l'historique Git ne suffit pas : quelqu'un a peut-être déjà cloné le dépôt.

## Le piège

`ansible-playbook --diff` affiche le contenu des fichiers modifiés. Si ton template contient des secrets, ils s'affichent en clair dans ton terminal, et dans les logs de ta CI à la case 10.

Sur la tâche qui écrit le fichier, ajoute `diff: false`. Ansible signale toujours le changement, sans afficher le contenu.

## Bonus : bloquer le prochain secret

```bash
bash installer-hook-gitleaks.sh
```

Chaque `git commit` passe par gitleaks. Un secret détecté, et le commit est refusé.

Ne compte pas que sur lui. Pendant le test de Nico, gitleaks a bloqué une clé API au format reconnaissable, et il a laissé passer `SMTP_PASSWORD="Bergamote-Smtp-7731"`. Un mot de passe qui ressemble à des mots n'a rien de suspect pour un détecteur. C'est un filet de sécurité, pas une garantie.

## Critère de réussite

- `secrets.yaml` est commité, et `git show` n'affiche que des valeurs `ENC[...]`.
- Le playbook déploie la boutique avec les secrets déchiffrés dans `/etc/quiche/quiche.env`, droits 640.
- `--check --diff` n'affiche aucun secret.
- Le mot de passe du 2 décembre a été changé.

## L'IA en renfort

Demande-lui comment brancher gitleaks dans ta CI, en plus du hook local, pour bloquer les secrets même chez ceux qui n'ont pas installé le hook.

Sa limite, évidente mais je la vois tous les jours : ne lui colle jamais ton fichier en clair pour qu'elle t'aide à le chiffrer. Une fois collé, il est sorti.

## La prise de hauteur

Un secret dans Git, ce n'est pas la faute de Nico. C'est un process qui permettait la faute.
Corrige le process, pas la personne.

## Partage

Poste ton `git show` avec ses `ENC[...]` (aucun risque, c'est fait pour) avec `#SortirDeLaSalleServeur`.

Le playbook complet et un exemple de fichier chiffré sont dans [solution/](solution/).

Demain, case 09 : l'image Docker de 1,8 Go.
