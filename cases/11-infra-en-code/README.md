# Case 11 · L'infra en code

Durée : 30 minutes

## L'histoire

Hubert : On peut avoir le même serveur chez un deuxième hébergeur, au cas où ?
Nico ouvre la console web. 47 clics plus tard, il ne sait plus ce qu'il a coché.
Et personne ne pourra refaire la même chose dans six mois.

## Le défi

Décrire l'infra de la boutique dans des fichiers, la créer avec OpenTofu, la casser, et la laisser se réparer.

Pour que tout le monde puisse le faire gratuitement, ce soir on pilote Docker sur ta VM : une image, un volume, un conteneur. Le principe est exactement celui d'un vrai serveur chez un hébergeur. L'exemple Scaleway est dans `solution/scaleway/`.

## Prérequis

- OpenTofu 1.10 ou plus : https://opentofu.org/docs/intro/install/
- Docker, déjà installé à la case 09.

## Les étapes

1. Complète le squelette. Deux TODO :

   ```bash
   cd cases/11-infra-en-code/squelette
   ```

   - TODO 1 : décrire le conteneur de la boutique ;
   - TODO 2 : chiffrer le fichier d'état.

2. Donne les secrets par variables d'environnement, jamais dans un fichier commité :

   ```bash
   export TF_VAR_passphrase_etat="une-phrase-de-passe-d-au-moins-16-caracteres"
   export TF_VAR_paiement_cle_api="la-cle"
   ```

3. Lis le plan avant de toucher à quoi que ce soit :

   ```bash
   tofu init
   tofu plan
   ```

   `Plan: 3 to add`. Rien n'existe encore, et tu sais exactement ce qui va être créé.

4. Applique, puis relance le plan :

   ```bash
   tofu apply
   curl http://127.0.0.1:8000/health
   tofu plan
   ```

   Deuxième plan : `No changes. Your infrastructure matches the configuration.`

5. Casse-la, comme Kévin le ferait :

   ```bash
   docker rm -f quiche-boutique
   tofu plan
   tofu apply
   ```

   OpenTofu voit qu'il manque le conteneur et ne recrée que lui.

6. Tout détruire, tout recréer :

   ```bash
   tofu destroy
   tofu apply
   ```

   Même résultat, à l'identique.

## Le piège

Le fichier d'état, `terraform.tfstate`, contient tout ce qu'OpenTofu sait de ton infra, secrets compris : la clé API passée au conteneur y est en clair.

Deux règles :
- Il ne va jamais dans Git. Le `.gitignore` de la case 02 l'exclut déjà.
- Tu le chiffres. OpenTofu sait le faire nativement, avec le bloc `encryption` du TODO 2. Sans la phrase de passe, il est illisible. Terraform ne propose pas ce chiffrement nativement.

Et attention à `tofu destroy` : il supprime aussi le volume, donc la base et les commandes. En prod, ajoute `lifecycle { prevent_destroy = true }` sur ce qui ne doit jamais disparaître.

## Critère de réussite

- Le deuxième `tofu plan` affiche `No changes`.
- Un conteneur supprimé à la main est recréé par `tofu apply`, et seulement lui.
- `grep` de ta clé API dans `terraform.tfstate` ne trouve rien.
- `destroy` puis `apply` redonnent une boutique qui répond.

## L'IA en renfort

Très bonne pour écrire du HCL.
Sa limite : elle invente parfois des arguments de provider qui n'existent pas, ou qui ont changé de nom entre deux versions majeures. `tofu validate` et la doc du provider ont le dernier mot.

## La prise de hauteur

L'infra en code se relit, se discute et se valide en merge request. Comme le code.
C'est là que l'ops et le dev commencent à parler la même langue. Et le pipeline de la case 10 peut lancer `tofu plan` sur chaque proposition de changement.

## Partage

Poste ton deuxième `tofu plan` avec `#SortirDeLaSalleServeur`. « No changes », c'est la plus belle phrase de la journée.

La solution locale testée, et l'exemple Scaleway, sont dans [solution/](solution/).

Demain samedi, case 12 : Hubert envoie un SMS à 22h.
