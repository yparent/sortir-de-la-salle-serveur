# Case 11 · Le squelette à compléter. Deux TODO.
# Aucun compte chez un hébergeur nécessaire. Même logique qu'un vrai serveur : on décrit, on planifie, on applique.
#
#   export TF_VAR_passphrase_etat="une-phrase-de-passe-d-au-moins-16-caracteres"
#   export TF_VAR_paiement_cle_api="la-vraie-cle"
#   tofu init && tofu plan && tofu apply

terraform {
  required_version = ">= 1.10"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.7"
    }
  }

  # TODO 2 · Chiffre le fichier d'état avec un bloc encryption :
  #          key_provider "pbkdf2" (phrase de passe = var.passphrase_etat),
  #          method "aes_gcm", puis state et plan avec enforced = true.
}

provider "docker" {}

# L'image de la case 09, construite depuis la racine du dépôt.
resource "docker_image" "quiche" {
  name = "quiche:tofu"

  build {
    context    = "${path.module}/../../.."
    dockerfile = "cases/09-une-image-propre/solution/Dockerfile"
  }
}

resource "docker_volume" "donnees" {
  name = "quiche-donnees"
}

# TODO 1 · Décris le conteneur de la boutique (resource "docker_container") :
#          image = docker_image.quiche.image_id, port 8000, le volume monté sur /data,
#          et les variables d'environnement QUICHE_BANNIERE et QUICHE_PAIEMENT_CLE_API.
