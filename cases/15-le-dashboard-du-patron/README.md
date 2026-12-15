# Case 15 · Le dashboard que le patron comprend

Durée : 30 minutes.

## L'histoire

Lundi soir, Nico montre fièrement Prometheus à Hubert. Courbes de CPU, mémoire, charge système.

Hubert regarde dix secondes :

> C'est joli. Et là-dedans, on a vendu combien de quiches aujourd'hui ?

Nico n'a pas la réponse. Il a quarante métriques sur le serveur et aucune sur la boutique.

## Le défi

Mettre sur un écran les chiffres qu'Hubert regarde vraiment :

- les quiches vendues aujourd'hui ;
- le chiffre du jour ;
- l'écart avec le même jour la semaine dernière, à la même heure ;
- depuis combien de temps on n'a pas eu de commande.

Le dernier, c'est celui qui aurait prévenu le 12 décembre. Une boutique qui ne vend rien un samedi à 9h40, ça se voit.

## Comment ça marche

```
base SQLite ──> metriques_boutique.py ──> quiche.prom ──> node_exporter ──> Prometheus ──> Grafana
               (toutes les minutes)     (textfile collector)
```

Pas besoin de toucher au code de la boutique. Un petit script lit la base en lecture seule, écrit un fichier texte, et node_exporter le publie avec le reste. C'est le textfile collector : le moyen le plus simple de faire entrer n'importe quel chiffre dans Prometheus.

## Les étapes

1. **Demande à ton Hubert** (5 min, avant de toucher au clavier).
   Quels sont les trois chiffres qu'il regarde le matin ? Note ses mots à lui, ce seront les titres des panneaux.

2. **Installe le script** (10 min).

   ```bash
   sudo install -d -o quiche -g quiche -m 0755 /var/lib/node_exporter/textfile
   sudo install -m 0755 metriques_boutique.py /opt/quiche/
   sudo -u quiche python3 /opt/quiche/metriques_boutique.py --stdout
   ```

   Tu dois voir tes chiffres au format Prometheus. Puis le timer, toutes les minutes :

   ```bash
   sudo cp solution/systemd/quiche-metriques.* /etc/systemd/system/
   sudo systemctl daemon-reload
   sudo systemctl enable --now quiche-metriques.timer
   cat /var/lib/node_exporter/textfile/quiche.prom
   ```

3. **Branche node_exporter sur le dossier** (5 min).
   Dans le `compose.yaml` de la case 14, ajoute à node_exporter :

   ```yaml
         - --collector.textfile.directory=/host/var/lib/node_exporter/textfile
   ```

   Ou repars directement de `solution/compose.yaml`, qui ajoute aussi Grafana. Dans Prometheus, tape `quiche_commandes_aujourdhui` : tes produits doivent apparaître.

4. **Lance Grafana avec le tableau de bord tout prêt** (10 min).

   ```bash
   cd solution
   cp env.example .env       # puis mets une vraie phrase de passe dedans
   docker compose up -d
   ```

   Depuis ton poste :

   ```bash
   ssh -L 3000:127.0.0.1:3000 ta-vm
   ```

   Ouvre http://localhost:3000, connecte-toi avec admin et la phrase de passe du `.env`. Le tableau « Quiche & Clic : la boutique aujourd'hui » est dans le dossier Quiche & Clic.

5. **Renomme les panneaux avec les mots de ton Hubert.** Le fichier est `solution/grafana/dashboards/quiche-patron.json`.

## Les règles d'un tableau de bord pour le patron

- **Ses mots, pas les tiens.** « Quiches vendues aujourd'hui », pas `sum(quiche_commandes_aujourdhui)`.
- **Un chiffre, une couleur, une décision.** Si un panneau ne peut pas changer ce qu'il fait dans la journée, retire-le.
- **Une comparaison.** 42 quiches, c'est bien ? Sans le chiffre de la semaine dernière, personne ne sait.
- **Un panneau qui dit si les chiffres sont à jour.** Sinon, le jour où le script s'arrête, Hubert regarde des chiffres figés et croit que tout va bien.
- **Huit panneaux maximum.** Au-delà, plus personne ne lit.

## L'IA en renfort

Le JSON d'un tableau de bord Grafana fait vite 500 lignes. L'IA est très bonne pour le modifier :

```
Voici le JSON de mon tableau de bord Grafana.
Ajoute un panneau stat « Panier moyen du jour » qui divise
quiche_chiffre_affaires_aujourdhui_euros par le nombre de commandes du jour.
Garde la même source de données et le même style.
```

La limite : elle ne sait pas quels chiffres comptent pour ton patron. Si tu lui demandes « fais-moi un dashboard métier », tu auras douze panneaux génériques. La question à Hubert de l'étape 1, aucune IA ne peut la poser à ta place.

Et le JSON qu'elle te rend, tu le relis : il arrive qu'elle change l'`uid` de la source de données ou supprime un panneau au passage.

## Pour aller plus loin

- Le script tourne sous l'utilisateur `quiche`, ouvre la base en lecture seule et ne peut écrire que dans le dossier textfile. Relis l'unité systemd pour voir comment.
- Hubert veut voir le tableau sur son téléphone ? Ne publie pas Grafana sur internet sans protection. Si la case 20 gagne le vote, on le fera proprement derrière Caddy.
- Demain, case 16 : l'alerte qui ne réveille pas pour rien. Et le vote pour la case 20.

La solution est dans `solution/`.
