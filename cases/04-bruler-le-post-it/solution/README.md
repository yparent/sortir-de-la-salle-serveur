# Solution · Le SSH de QUICHE-PROD-01 après la case 04

## Le piège, reproduit

Nico a d'abord appelé son fichier `99-quiche.conf`. Sur son image cloud, il y avait aussi un `50-cloud-init.conf` avec `PasswordAuthentication yes`.

```
$ sudo bash verif-ssh.sh
Syntaxe sshd : OK

Configuration effective :
  OK        permitrootlogin                no
  OK        pubkeyauthentication           yes
  A REVOIR  passwordauthentication         yes (attendu : no)
  OK        kbdinteractiveauthentication   no
  OK        maxauthtries                   3
  OK        x11forwarding                  no

1 option(s) à revoir.
Piste n°1 : un autre fichier de /etc/ssh/sshd_config.d/ est lu avant le tien.
    50-cloud-init.conf
    99-quiche.conf
```

Sa config disait `no`. sshd appliquait `yes`, parce que `50-` est lu avant `99-` et que la première valeur gagne.

## Après renommage en 00-quiche-durcissement.conf

```
$ sudo bash verif-ssh.sh
Syntaxe sshd : OK

Configuration effective :
  OK        permitrootlogin                no
  OK        pubkeyauthentication           yes
  OK        passwordauthentication         no
  OK        kbdinteractiveauthentication   no
  OK        maxauthtries                   3
  OK        x11forwarding                  no

Tout est bon. Teste une NOUVELLE connexion avant de fermer ta session actuelle.
```

## Et si la config est cassée

```
$ sudo bash verif-ssh.sh
/etc/ssh/sshd_config.d/01-casse.conf line 1: unsupported option "peutetre".
ERREUR : la configuration sshd est invalide. Ne recharge surtout pas le service.
```

`sshd -t` avant chaque rechargement. Toujours. Un reload avec une config invalide, et la prochaine connexion échoue.

## Ce que Nico a fait du post-it

Il l'a brûlé. Puis il a changé le mot de passe root quand même : le stagiaire de l'été l'a peut-être noté ailleurs.

## Les fichiers à versionner

Le fichier `00-quiche-durcissement.conf` va dans le dépôt `infra-quiche` de la case 02. Les clés, jamais.
