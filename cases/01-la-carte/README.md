# Case 01 · La carte de ce qui tourne

Durée : 20 minutes

## L'histoire

Black Friday, 9h04. La boutique de Quiche & Clic tombe.
Nico met 3 heures à trouver pourquoi. Parce que personne, même pas lui, ne sait ce qui tourne vraiment sur QUICHE-PROD-01.

## Le défi

Dresser l'inventaire réel de ton serveur le plus critique, et écrire pour chaque élément ce qui casse s'il tombe.

## Les étapes

1. Connecte-toi à ta VM, ou à un serveur que tu as le droit d'inspecter.

2. Lance le script de collecte fourni. Il ne fait que lire, il ne modifie rien :

   ```bash
   curl -fsSLO https://raw.githubusercontent.com/yparent/sortir-de-la-salle-serveur/main/cases/01-la-carte/inventaire.sh
   less inventaire.sh   # toujours lire un script avant de le lancer
   sudo bash inventaire.sh
   ```

   Ou à la main, si tu préfères :

   ```bash
   sudo ss -tulpn                                        # ports ouverts et processus
   systemctl list-units --type=service --state=running   # services actifs
   systemctl list-timers --all                           # timers systemd, souvent oubliés
   sudo crontab -l ; crontab -l ; ls /etc/cron.d         # tâches planifiées
   df -h                                                 # disques
   ```

3. Copie `INVENTAIRE.example.md` en `INVENTAIRE.md` et remplis une ligne par élément trouvé : à quoi ça sert, qui l'utilise, ce qui casse si ça tombe.

4. Pour chaque ligne où tu ne sais pas répondre, note un point d'interrogation. Ce sont tes angles morts. C'est le vrai résultat du jour.

## Critère de réussite

- `INVENTAIRE.md` existe et couvre chaque port ouvert, chaque service actif et chaque tâche planifiée.
- La colonne « Si ça tombe » est remplie, ou porte un point d'interrogation assumé.
- Tu peux expliquer ton serveur à quelqu'un en 2 minutes avec ce fichier.

## L'IA en renfort

Colle ton inventaire dans un assistant IA, sans IP ni noms de clients, et demande :

> À partir de cet inventaire, génère un schéma Mermaid des dépendances entre services. Signale les dépendances que tu supposes sans pouvoir les déduire du texte.

Sa limite : elle va inventer des liens qui n'existent pas. Vérifie chaque flèche avant de garder le schéma.

## La prise de hauteur

On ne transforme pas ce qu'on ne voit pas.
Le premier livrable d'un leader tech, ce n'est pas un outil. C'est une carte que tout le monde comprend.

## Bonus

Fais-le avec un collègue. Celui qui découvre ton serveur posera les questions que tu ne poses plus.

## Partage

Poste ton inventaire (anonymisé) ou ton schéma sur LinkedIn avec `#SortirDeLaSalleServeur`.

La solution de référence, l'inventaire de QUICHE-PROD-01, est dans [solution/](solution/). Essaie avant de regarder.

Demain, case 02 : tout dans Git.
