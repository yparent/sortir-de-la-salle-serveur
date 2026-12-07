# Solution · Le playbook de Nico

```bash
cd cases/07-le-playbook/solution
ansible-playbook -i ../inventory.ini site.yml
```

## Premier passage, sur une VM vierge

Toutes les tâches passent en `changed` : utilisateur, dossiers, code, config, catalogue, service.

## Deuxième passage

```
PLAY RECAP *********************************************************************
quiche-prod-01             : ok=12   changed=0    unreachable=0    failed=0    skipped=1
```

`changed=0`. Le `skipped=1`, c'est l'insertion du catalogue : la table n'est pas vide, donc Ansible ne la touche pas. Exactement ce que le `deploy.sh` de la case 03 faisait avec un `if`.

## La dérive détectée

Kévin a ajouté une ligne à la main dans la config :

```
$ ansible-playbook -i ../inventory.ini site.yml --check --diff
--- before: /etc/quiche/quiche.env
+++ after: quiche.env.j2
-QUICHE_BANNIERE="Promo XXL"
```

Au passage suivant, Ansible remet le fichier comme dans Git, et redémarre la boutique.

## deploy.sh contre site.yml

| Dans deploy.sh (case 03) | Dans site.yml |
| --- | --- |
| `id quiche \|\| useradd ...` | module `user` |
| `install -d` | module `file` |
| `cmp -s` puis `install` | module `copy`, qui compare tout seul |
| `grep -qxF ... \|\| echo >>` | module `template`, qui écrit le fichier entier |
| `CHANGEMENTS=$((CHANGEMENTS + 1))` | `changed=` dans le `PLAY RECAP` |
| `if [ "$CODE_CHANGE" -eq 1 ]; then restart` | `notify` + handler |
| boucle `curl` sur `/health` | module `uri` avec `until` |

Chaque ligne de logique que Nico avait écrite à la main en bash est devenue une option d'un module.

## Le deuxième serveur d'Hubert

```ini
[quiche]
quiche-prod-01 ansible_host=192.168.1.50 ansible_user=nico
quiche-prod-02 ansible_host=192.168.1.51 ansible_user=nico
```

Une ligne. Le même playbook. Plus de 2 jours de travail à la main.

## Vérifié avec

ansible-core 2.22 et ansible-lint 26.11 (profil `production`, 0 erreur).
