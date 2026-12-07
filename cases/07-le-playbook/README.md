# Case 07 · Le playbook

Durée : 30 minutes

## L'histoire

Lundi, 9h. Hubert veut un deuxième serveur pour encaisser le rush de Noël.
Nico calcule : 2 jours pour tout refaire à la main.
Hubert : Tu as 2 heures.

## Le défi

Remplacer le `deploy.sh` de la case 03 par un playbook Ansible. Même résultat, mais un deuxième serveur ne coûte plus qu'une ligne dans un inventaire.

## Prérequis

Sur ton poste (ou sur la VM elle-même) :

```bash
python3 -m pip install --user ansible-core
ansible --version
```

## Les étapes

1. Copie l'inventaire et adapte l'adresse de ta VM :

   ```bash
   cp inventory.ini.example inventory.ini
   ansible -i inventory.ini quiche -m ping
   ```

   Un `pong` en vert : Ansible joint ta VM.

2. Complète `site.yml`. Les deux premières tâches sont faites. Les 7 TODO reprennent, une par une, les étapes du `deploy.sh` de la case 03.

3. Regarde ce que le playbook ferait, sans rien changer :

   ```bash
   ansible-playbook -i inventory.ini site.yml --check --diff
   ```

4. Applique, puis relance une deuxième fois :

   ```bash
   ansible-playbook -i inventory.ini site.yml
   ansible-playbook -i inventory.ini site.yml
   ```

   Au deuxième passage, la ligne `PLAY RECAP` doit afficher `changed=0`.

5. Le test de la dérive : modifie la config à la main sur la VM, comme Kévin le ferait.

   ```bash
   echo 'QUICHE_BANNIERE="Promo XXL"' | sudo tee -a /etc/quiche/quiche.env
   ansible-playbook -i inventory.ini site.yml --check --diff
   ```

   Ansible te montre la ligne en trop. Le passage suivant la retire.

## Le piège

Si tu vois cette erreur sur une tâche avec `become_user: quiche` :

```
Failed to set permissions on the temporary files Ansible needs to create when becoming an unprivileged user
```

Ansible doit donner au compte `quiche` l'accès à ses fichiers temporaires, et il a besoin pour ça du paquet `acl`. C'est pour ça que la première tâche l'installe. Sur une Debian minimale, il n'est pas là par défaut.

## Critère de réussite

- Le deuxième passage affiche `changed=0`.
- `curl http://127.0.0.1:8000/api/produits` renvoie 5 quiches, pas 10.
- Une modification à la main de `/etc/quiche/quiche.env` est détectée par `--check --diff` et corrigée au passage suivant.

## L'IA en renfort

Donne ton `INVENTAIRE.md` de la case 01 et le `deploy.sh` de la case 03 à un assistant IA, et demande un premier jet de playbook.

Sa limite : elle adore les modules `shell` et `command`. Remplace-les par les vrais modules (`apt`, `copy`, `template`, `systemd_service`). Un `command` ne sait pas dire s'il a changé quelque chose : tu perds l'idempotence, et tu retombes dans la case 03.

Passe aussi `ansible-lint site.yml` sur ce qu'elle te donne. Il attrape ce qu'elle oublie.

## La prise de hauteur

Le deuxième serveur ne coûte plus 2 jours. Il coûte une ligne dans un inventaire.
Ça, Hubert le comprend. Montre-le-lui, avec le `changed=0` à l'écran.

## Partage

Poste ton `PLAY RECAP` du deuxième passage avec `#SortirDeLaSalleServeur`.

La solution complète est dans [solution/](solution/).

Demain, case 08 : Nico fait un `git log`. Et il pâlit.
