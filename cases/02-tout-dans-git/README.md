# Case 02 · Tout dans Git

Durée : 20 minutes

## L'histoire

Josiane : Nico, tu as changé quoi sur le serveur hier ?
Nico : Rien. Enfin, je crois.

Le problème, ce n'est pas qu'il ait oublié. C'est que rien ne permet de le savoir.

## Le défi

Mettre la configuration réelle de ton serveur dans un dépôt Git, sans y faire entrer un seul secret.

## Avant de commencer

Ton dépôt d'infra est privé. Toujours.
Ce dépôt-ci est public parce qu'il ne contient que des exemples. Le tien contiendra des noms de machines, des chemins, des ports. Rien de tout ça ne doit être public.

## Les étapes

1. Sur ta VM, crée le dépôt :

   ```bash
   mkdir -p ~/infra-quiche && cd ~/infra-quiche
   git init
   ```

2. Pose le `.gitignore` avant tout le reste. Pas au deuxième commit, au premier :

   ```bash
   curl -fsSL -o .gitignore https://raw.githubusercontent.com/yparent/sortir-de-la-salle-serveur/main/cases/02-tout-dans-git/gitignore.example
   ```

3. Copie les configurations repérées dans ton inventaire de la case 01. Le script fourni le fait pour nginx, les unités systemd locales et les crontabs. Il lit, il copie, il ne modifie rien sur le système :

   ```bash
   curl -fsSLO https://raw.githubusercontent.com/yparent/sortir-de-la-salle-serveur/main/cases/02-tout-dans-git/collecte-configs.sh
   less collecte-configs.sh
   sudo bash collecte-configs.sh ~/infra-quiche
   ```

   À la fin, il cherche les mots qui sentent le secret (password, token, secret, api_key...) et te liste les fichiers à vérifier.

4. Vérifie chaque fichier signalé. Un secret trouvé ? Tu le retires du fichier et tu le notes ailleurs. Il sera chiffré à la case 08.

5. Regarde ce qui va partir, puis commite :

   ```bash
   git status
   git add .
   git commit -m "État réel de la prod au 2 décembre"
   ```

6. Pousse vers un dépôt privé sur GitHub ou GitLab.

## Bonus 5 minutes : etckeeper

etckeeper versionne `/etc` tout seul, avec un commit à chaque installation de paquet et un commit quotidien.

```bash
sudo apt install etckeeper
sudo etckeeper vcs log --oneline | head
```

La prochaine fois que Josiane demande ce qui a changé, tu as la réponse. Avec la date.
etckeeper reste local à la machine : ne pousse pas `/etc` vers un dépôt distant, il contient des clés.

## Critère de réussite

- `git log` montre au moins un commit avec la configuration réelle de ton serveur.
- `.gitignore` est dans le premier commit.
- `git grep -niE "password|secret|token"` ne renvoie aucune valeur sensible.
- Ton dépôt distant est privé.

## L'IA en renfort

Fais un changement de config, puis donne le diff à un assistant IA :

> Voici un diff de configuration. Propose un message de commit qui explique pourquoi ce changement a été fait, pas seulement ce qui a changé. Pose-moi une question si tu ne peux pas déduire le pourquoi.

Sa limite : elle ne connaît pas le pourquoi. Toi oui. Corrige-la.

## La prise de hauteur

La mémoire de l'équipe ne doit pas vivre dans ta tête.
L'admin qui garde tout pour lui se croit indispensable. En vrai, il est juste impossible à promouvoir.

## Partage

Poste ton `git log --oneline` (anonymisé) sur LinkedIn avec `#SortirDeLaSalleServeur`.

Le dépôt de Nico, avec ses bons et ses mauvais messages de commit, est dans [solution/](solution/).

Demain, case 03 : Nico lance son script deux fois. Et la boutique affiche chaque quiche en double.
