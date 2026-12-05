# Case 05 · La sauvegarde qui prouve

Durée : 30 minutes

## L'histoire

Ce soir, c'est le défilé de la Saint-Nicolas à Nancy. Le saint ressuscite trois enfants après 7 ans au saloir.
Nico, lui, n'a jamais restauré sa base.

Il a des sauvegardes. Il le jure. Il ne les a juste jamais ouvertes.
Et dans son inventaire de la case 01, elles dorment sur le même disque que la base.

## Le défi

Sauvegarder la boutique hors du serveur, puis prouver que la restauration marche, avec un chiffre : ton vrai RPO.

## Prérequis

- La boutique déployée à la case 03.
- restic : `sudo apt install restic`
- Un endroit hors du serveur pour le dépôt : un autre serveur en SFTP, un bucket S3. Pour apprendre seulement, un dossier local marche, mais un disque mort emporterait la prod et la sauvegarde.

## Les étapes

1. Configure restic :

   ```bash
   sudo install -m 600 restic.env.example /etc/quiche/restic.env
   sudo nano /etc/quiche/restic.env                 # adapte RESTIC_REPOSITORY
   sudo sh -c 'head -c 32 /dev/urandom | base64 > /root/.restic-quiche.pass'
   sudo chmod 600 /root/.restic-quiche.pass
   sudo bash -c 'source /etc/quiche/restic.env && restic init'
   ```

   Garde une copie du mot de passe ailleurs, dans ton coffre de mots de passe. Sans lui, ta sauvegarde est illisible, y compris pour toi.

2. Pose un premier témoin, puis sauvegarde :

   ```bash
   sudo bash temoin.sh
   sudo bash sauvegarde.sh
   ```

   Le script ne copie pas le fichier de la base à chaud. Il passe par l'API backup de SQLite, qui gère les écritures en cours. Pour PostgreSQL ou MySQL, même principe : un dump (`pg_dump`, `mysqldump`), jamais les fichiers.

3. La seule question qui compte : est-ce que ça se restaure ?

   ```bash
   sudo bash restauration-test.sh
   ```

   Le script restaure dans un dossier temporaire, sans toucher à la prod. Il vérifie l'intégrité, compare le nombre de produits avec la prod, puis lit le dernier témoin pour calculer combien de données tu perdrais si la prod mourait maintenant.

4. Vérifie que le dépôt lui-même n'est pas abîmé, en relisant un échantillon des données :

   ```bash
   sudo bash -c 'source /etc/quiche/restic.env && restic check --read-data-subset=5%'
   ```

5. Automatise. Dans `sudo crontab -e` :

   ```
   0 * * * *  bash /chemin/vers/temoin.sh >/dev/null
   30 2 * * * bash /chemin/vers/sauvegarde.sh >> /var/log/quiche-sauvegarde.log 2>&1
   0 6 * * 1  bash /chemin/vers/restauration-test.sh >> /var/log/quiche-restauration.log 2>&1
   ```

   Un témoin par heure, une sauvegarde par nuit, un test de restauration chaque lundi matin.

## L'astuce du témoin

Le RPO, c'est la quantité de données que tu acceptes de perdre. Tout le monde l'écrit dans un contrat. Presque personne ne le mesure.

Le témoin est une ligne horodatée insérée chaque heure. Après restauration, la plus récente te dit jusqu'où remontent vraiment tes données. Si ta sauvegarde de 2h a planté la nuit dernière sans que personne ne le voie, le témoin te le dira : tu ne perdrais pas 24 heures, mais 26.

## Critère de réussite

- `restauration-test.sh` affiche RESTAURATION VALIDÉE.
- Tu connais ton RPO réel, en minutes.
- `restic check --read-data-subset=5%` ne trouve aucune erreur.
- Le dépôt restic n'est pas sur le même disque que la base.

## L'IA en renfort

Elle écrit très bien un script de restauration automatique. Donne-lui ton contexte (type de base, emplacement, outil) et demande-lui un script qui restaure, vérifie et sort en erreur si quelque chose cloche.

Sa limite : elle ne sait pas ce qu'est une donnée juste pour ta compta. Pour ça, il faut demander à Josiane. C'est le sujet de la case 13 et du post de demain.

## La prise de hauteur

Une sauvegarde est une promesse. La restauration est la preuve.
Un leader tech vend des preuves.

## Partage

Poste la sortie de ton `restauration-test.sh`, avec ton RPO réel, et `#SortirDeLaSalleServeur`.

Ce que Nico a découvert en le lançant est dans [solution/](solution/).

Demain, case 06 : et si Nico se faisait renverser par un char du défilé ?
