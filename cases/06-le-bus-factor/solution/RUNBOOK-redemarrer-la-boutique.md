# Runbook : redémarrer la boutique après une panne

Dernière mise à jour : 6 décembre 2026 par Nico
Dernier test par quelqu'un d'autre : 6 décembre 2026 par Josiane (comptable, zéro expérience Linux)

## Quand utiliser ce runbook

- Le site affiche une erreur, une page blanche, ou ne charge plus.
- Un client appelle pour dire qu'il ne peut pas commander.

## Ce qu'il te faut

- Le compte `astreinte` sur QUICHE-PROD-01. Mot de passe de la clé : dans le coffre, entrée « astreinte SSH ».
- Un terminal. Sur Windows : PowerShell. Sur Mac : l'application Terminal.
- Temps estimé : 10 minutes.

## Les étapes

1. Connecte-toi au serveur :

   ```bash
   ssh quiche-prod
   ```

   Si tout va bien, tu vois une ligne qui finit par `$`.
   Sinon : la clé n'est pas sur ce poste. Prends le PC portable d'astreinte, dans le tiroir de Nico.

2. Lance la vérification :

   ```bash
   bash ~/outils/verif-boutique.sh
   ```

   Chaque ligne affiche `[OK]` ou `[KO]`. Chaque `[KO]` te dit à quelle étape aller.

3. Le service est arrêté ? Redémarre-le :

   ```bash
   sudo systemctl restart quiche-app
   ```

   Puis relance l'étape 2.

4. La boutique ne répond toujours pas ? Lis les 30 dernières lignes de log :

   ```bash
   sudo journalctl -u quiche-app -n 30 --no-pager
   ```

   Copie ces lignes et envoie-les dans le canal #incidents. Ne cherche pas à les comprendre.

5. Le disque est plein ? Supprime les vieilles copies de base locales, déjà sauvegardées dans restic :

   ```bash
   sudo find /var/backups/quiche -name 'quiche-*.db' -mtime +3 -delete
   ```

   Puis relance l'étape 3.

6. Le catalogue est vide, ou rien ne marche après 20 minutes ? Arrête-toi. Appelle Nico au 06 XX XX XX XX, puis Hubert. Ne tente pas de restauration seul.

## À quoi ressemble le succès

`verif-boutique.sh` affiche `TOUT VA BIEN`. Et sur ton téléphone, en 4G, la page d'accueil de la boutique affiche les quiches.

## Qui prévenir

| Quand | Qui | Comment |
| --- | --- | --- |
| Au début de l'incident | Hubert | SMS : « Boutique en panne, je suis dessus » |
| Quand c'est réglé | Hubert et #incidents | Message avec l'heure de retour |
| Si rien ne marche après 20 minutes | Nico | Appel, même la nuit |

## Les trous trouvés lors du test de Josiane

| Où elle a bloqué | Ce que Nico a corrigé |
| --- | --- |
| « C'est quoi un terminal ? » | Ajout de la ligne Windows / Mac dans « Ce qu'il te faut » |
| La première version disait `ssh nico@10.0.0.10`. Elle n'avait ni la clé ni le compte. | Création d'un compte `astreinte`, clé dans le coffre, alias `quiche-prod` |
| « Comment je sais si ça a marché ? » | Ajout de `verif-boutique.sh` et de la section « À quoi ressemble le succès » |
| Elle a voulu lire les logs pour comprendre. 15 minutes perdues. | Étape 4 : « Ne cherche pas à les comprendre », on transmet |
| Le numéro de Nico n'était écrit nulle part | Section « Qui prévenir » |

Cinq trous dans un runbook de six étapes. Nico pensait qu'il était clair. Il l'était, pour lui.
