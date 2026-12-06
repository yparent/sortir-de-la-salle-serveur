# Case 06 · Le bus factor

Durée : 30 minutes

## L'histoire

Hubert, en réunion : Si Nico se fait renverser par un char de la Saint-Nicolas, on fait comment ?
Silence. Josiane regarde ses chaussures.

Le bus factor de Quiche & Clic, c'est 1. Le nombre de personnes qui peuvent disparaître avant que tout s'arrête.
Et ce 1 n'a pas pris de vacances depuis 2023.

## Le défi

Écrire un runbook pour une seule procédure, le faire suivre par quelqu'un qui n'est pas admin, et corriger chaque endroit où il bloque.

## Les étapes

1. Choisis une seule procédure. La plus fréquente ou la plus stressante. Chez Nico : redémarrer la boutique après une panne.

2. Copie `RUNBOOK.modele.md` et remplis-le. Pour chaque étape : la commande exacte à copier-coller, ce qu'on doit voir si ça marche, quoi faire sinon.

3. Donne à ton runbook un moyen simple de savoir si c'est réglé. Pour la boutique, `verif-boutique.sh` répond en `[OK]` et `[KO]`, et chaque `[KO]` renvoie à une étape du runbook :

   ```bash
   bash verif-boutique.sh
   ```

4. Le test, le vrai. Donne ton runbook à quelqu'un qui n'est pas admin : un collègue d'un autre service, ton conjoint, ton ado.
   Casse volontairement la boutique sur ta VM de test (`sudo systemctl stop quiche-app`), puis laisse-le faire.

   Tu ne parles pas. Tu regardes. Tu notes.

5. Chaque endroit où il a bloqué est un trou dans ta doc. Corrige-le dans le runbook, dans la section « Les trous trouvés ».

## Critère de réussite

- Quelqu'un qui n'est pas admin a remis la boutique en ligne avec ton runbook, sans ton aide.
- La section « Les trous trouvés » liste au moins un trou corrigé. Zéro trou, c'est que tu as aidé.
- Le runbook est versionné dans ton dépôt `infra-quiche` de la case 02.

## L'IA en renfort

Donne ton runbook à un assistant IA :

> Joue un débutant qui n'a jamais utilisé Linux et qui doit suivre ce runbook à 3h du matin. Pose toutes les questions que tu te poserais, même les plus bêtes, étape par étape.

Sa limite : un vrai humain bloquera là où l'IA passe sans voir. Elle ne sait pas que le PC de Josiane n'a pas de terminal ouvert, ni qu'elle n'a pas la clé SSH. Le test humain reste obligatoire.

## La prise de hauteur

Le jour où tu te rends remplaçable, tu peux enfin partir en vacances.
Et surtout passer à autre chose. On ne confie pas de nouveaux sujets à celui sans qui rien ne tourne.

## Partage

Poste le nombre de trous trouvés par ton testeur, et qui était ton testeur, avec `#SortirDeLaSalleServeur`.

Le runbook de Nico, testé par Josiane, est dans [solution/](solution/). Elle a trouvé 5 trous en 6 étapes.

## Fin de l'acte 1

En six cases, Nico voit son serveur, l'a versionné, sécurisé, sauvegardé, et n'est plus le seul à savoir le relancer.
Demain, case 07 : il arrête de tout faire à la main.
