# Solution · La boutique en code

Deux dossiers :

| Dossier | Ce qu'il crée | Testé |
| --- | --- | --- |
| `local/` | L'image de la case 09, un volume et le conteneur, dans Docker sur ta VM | Oui, de bout en bout |
| `scaleway/` | Un vrai serveur chez Scaleway, son IP et son pare-feu | Validé (`tofu validate`), pas déployé |

## local/ : ce que donne le test

```
$ tofu plan
Plan: 3 to add, 0 to change, 0 to destroy.

$ tofu apply -auto-approve
Apply complete! Resources: 3 added, 0 changed, 0 destroyed.
url_boutique = "http://127.0.0.1:8000"

$ tofu plan
No changes. Your infrastructure matches the configuration.
```

La dérive, réparée :

```
$ docker rm -f quiche-boutique
$ tofu plan
  # docker_container.boutique will be created
Plan: 1 to add, 0 to change, 0 to destroy.
```

Seul le conteneur est recréé. L'image et le volume, toujours là, ne sont pas touchés.

## Le fichier d'état chiffré

```
$ head -c 120 terraform.tfstate
{"serial":1,"lineage":"986f0e6b-...","meta":{"key_provider.pbkdf2.etat":"eyJzYWx0Ijoi...
$ grep -c "pk_test_fictif_123" terraform.tfstate
0
```

Avec une mauvaise phrase de passe :

```
Error message: failed to write backup file: decryption failed for all
```

## scaleway/ : avant de lancer un apply

Cet exemple coûte de l'argent dès l'`apply`. Il n'a pas été déployé pendant la préparation de la case.
- Le type d'instance est une variable obligatoire : les offres changent, vérifie la liste à jour avec `scw instance server-type list`.
- Le pare-feu n'ouvre SSH qu'à ton IP (`ip_admin`), et le web à tout le monde.
- L'IP publique en sortie va dans l'inventaire Ansible de la case 07. OpenTofu crée le serveur, Ansible le configure.

## Vérifié avec

OpenTofu 1.13.11, provider kreuzwerker/docker 4.7, provider scaleway/scaleway 2.94 (validation seule), Docker 29.
