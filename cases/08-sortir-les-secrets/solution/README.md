# Solution · Les secrets de Quiche & Clic

## Ce qui change par rapport à la case 07

- Une tâche `community.sops.load_vars` en `pre_tasks`, qui déchiffre `secrets.yaml` en mémoire.
- Le template écrit deux lignes de plus : `QUICHE_SMTP_MOT_DE_PASSE` et `QUICHE_PAIEMENT_CLE_API`.
- Le fichier de config passe en droits 640, groupe `quiche` : root et la boutique le lisent, les autres comptes non.
- `diff: false` sur la tâche du template.

## À quoi ressemble un fichier chiffré

Voir `secrets.yaml.chiffre-exemple`. Il a été chiffré avec une clé jetable, détruite depuis : personne ne peut le déchiffrer, c'est voulu.

```yaml
quiche_smtp_mot_de_passe: ENC[AES256_GCM,data:...,iv:...,tag:...,type:str]
quiche_paiement_cle_api: ENC[AES256_GCM,data:...,iv:...,tag:...,type:str]
sops:
    age:
        - recipient: age1...
```

## Le déploiement

```bash
ansible-galaxy collection install community.sops
ansible-playbook -i ../../07-le-playbook/inventory.ini site.yml
```

Sur le serveur :

```
$ ls -l /etc/quiche/quiche.env
-rw-r----- 1 root quiche 414 /etc/quiche/quiche.env
```

## --diff ne montre plus les secrets

Nico a modifié le mot de passe SMTP à la main sur le serveur, puis lancé `--check --diff` :

```
TASK [Écrire la configuration] ****
changed: [quiche-prod-01]
```

Le changement est détecté. Le contenu n'est pas affiché. Aucune trace du secret dans le terminal.

## Le test du hook gitleaks

Nico a essayé de commiter un fichier `oubli.env` avec deux secrets en clair :

```
Finding:     stripe_api_key = "REDACTED"
RuleID:      stripe-access-token
File:        oubli.env
Line:        2

WRN leaks found: 1
```

Commit refusé. Mais regarde bien : `leaks found: 1`. Il y avait deux secrets. La ligne `SMTP_PASSWORD="Bergamote-Smtp-7731"` est passée sans alerte.

gitleaks reconnaît les formats connus (clés de prestataires, tokens, clés privées) et les chaînes très aléatoires. Un mot de passe fait de mots lui échappe. D'où la règle de la case : on chiffre d'abord, on compte sur le hook ensuite.

## Vérifié avec

sops 3.13.3, age 1.1.1, gitleaks 8.30.1, community.sops 2.5.1, ansible-core 2.22. ansible-lint : profil `production`, 0 erreur.
