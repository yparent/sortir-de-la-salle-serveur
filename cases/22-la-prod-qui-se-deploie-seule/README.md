# Case 22 · La prod qui se déploie sans toi

Durée : 30 minutes.

## L'histoire

Hier, Nico a dit non à Kubernetes. Mais une chose le faisait quand même rêver dans la présentation de Kévin : « avec GitOps, la prod suit Git toute seule ».

Aujourd'hui, pour mettre la boutique à jour, Nico lance le playbook Ansible de la case 08 depuis son ordinateur portable. Son ordinateur. Avec sa clé. Quand il y pense.

Et Kévin a encore modifié un fichier à la main sur le serveur la semaine dernière, « juste pour tester ». Personne ne l'a vu.

## Le défi

Inverser le sens. Ce n'est plus Nico qui pousse vers le serveur : c'est le serveur qui va chercher sa configuration dans Git, toutes les 15 minutes, et l'applique.

- Un commit fusionné sur `main` arrive en prod tout seul, sans que Nico ait besoin d'être là.
- Une modification faite à la main sur le serveur est écrasée au passage suivant. Git redevient la seule vérité.
- Pendant le gel (case 12), le serveur ne change rien : il vérifie seulement, et signale les écarts.

Pas de Kubernetes, pas d'Argo CD. Juste `ansible-pull` et un timer systemd.

## Comment ça marche

```
Git (main protégée, case 10) <── le serveur lit toutes les 15 min
                                    │
                         gitops-run.sh (ansible-pull)
                                    │
             gel actif ? ──oui──> --check --diff : on signale, on ne touche à rien
                 │
                non
                 │
         le playbook de la case 08 est appliqué
                 │
      métriques pour Prometheus (case 15) : succès, changements, commit
```

## Les étapes

1. **Une clé de déploiement en lecture seule** (5 min). Ton repo est privé (case 02). Sur le serveur :

   ```bash
   sudo ssh-keygen -t ed25519 -N "" -f /root/.ssh/quiche-gitops -C "quiche-prod-01 gitops"
   sudo cat /root/.ssh/quiche-gitops.pub
   sudo sh -c 'ssh-keyscan github.com >> /root/.ssh/known_hosts'
   ```

   Sur GitHub : Settings > Deploy keys > Add deploy key. Colle la clé publique et **laisse décochée** « Allow write access ». Le serveur peut lire le repo, jamais y écrire.

2. **Installe le script et la config** (5 min).

   ```bash
   cd cases/22-la-prod-qui-se-deploie-seule
   sudo install -m 0755 gitops-run.sh /opt/quiche/
   sudo install -m 0755 ../12-savoir-dire-non/verif-gel.sh /opt/quiche/
   sudo install -m 0600 gitops.env.example /etc/quiche/gitops.env   # puis adapte REPO_URL
   ```

   La clé age de la case 08 doit être sur le serveur (`/root/.config/sops/age/keys.txt`) : c'est lui qui déchiffre les secrets maintenant.

3. **Premier passage à la main** (5 min).

   ```bash
   sudo bash -c 'set -a; . /etc/quiche/gitops.env; set +a; /opt/quiche/gitops-run.sh'
   ```

   Tu es en période de gel : le script passe en mode vérification et ne change rien. Pour tester l'application réelle sur ta VM de test : `EXCEPTION_GEL="test case 22"` devant la commande.

4. **Active le timer** (2 min).

   ```bash
   sudo cp systemd/quiche-gitops.* /etc/systemd/system/
   sudo systemctl daemon-reload
   sudo systemctl enable --now quiche-gitops.timer
   systemctl list-timers quiche-gitops.timer
   ```

5. **Teste la dérive** (5 min). Modifie la bannière à la main dans `/etc/quiche/quiche.env`, puis relance le service : `sudo systemctl start quiche-gitops.service`. Hors gel, ta modification disparaît. Pendant le gel, le journal signale l'écart.

6. **Branche la supervision** (8 min). Le script écrit `gitops.prom` dans le dossier du textfile collector. Ajoute les deux alertes de `alerte-gitops.yml` à celles de la case 16.

## L'IA en renfort

Fais relire ton workflow par une IA :

```
Voici mon script gitops-run.sh et mon unité systemd.
Le serveur applique toutes les 15 min un playbook Ansible tiré de Git.
Quels sont les scénarios où ça peut casser la prod ? Quels sont les risques
de sécurité (clés, droits, branche) ? Classe-les par gravité.
```

Les limites :

- Elle te proposera vite Argo CD ou Flux, qui sont faits pour Kubernetes. Rappelle-lui la case 21.
- Elle ne voit pas ta protection de branche sur GitHub. Si `main` n'est pas protégée, n'importe quel push part en prod dans les 15 minutes. C'est à toi de vérifier.

## Pour aller plus loin

- Le serveur ne fait confiance qu'à `main`. Cette branche doit être protégée : pull request obligatoire, pipeline vert (case 10).
- Demain, case 23 : un agent IA qui aide à diagnostiquer, en lecture seule. Pourquoi lecture seule ? Justement parce que tout ce qui modifie la prod passe maintenant par Git.

La solution est dans `solution/`.
