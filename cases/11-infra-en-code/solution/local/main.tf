# Case 11 · Solution locale : la boutique décrite en code, pilotée par OpenTofu dans Docker.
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

  # Le fichier d'état contient tout, y compris les secrets passés aux ressources.
  # OpenTofu le chiffre nativement : sans la phrase de passe, il est illisible.
  encryption {
    key_provider "pbkdf2" "etat" {
      passphrase = var.passphrase_etat
    }
    method "aes_gcm" "etat" {
      keys = key_provider.pbkdf2.etat
    }
    state {
      method   = method.aes_gcm.etat
      enforced = true
    }
    plan {
      method   = method.aes_gcm.etat
      enforced = true
    }
  }
}

provider "docker" {}

# L'image de la case 09, construite depuis la racine du dépôt.
resource "docker_image" "quiche" {
  name = "quiche:tofu"

  build {
    context    = "${path.module}/../../../.."
    dockerfile = "cases/09-une-image-propre/solution/Dockerfile"
  }
}

resource "docker_volume" "donnees" {
  name = "quiche-donnees"
}

resource "docker_container" "boutique" {
  name    = "quiche-boutique"
  image   = docker_image.quiche.image_id
  restart = "unless-stopped"

  ports {
    internal = 8000
    external = var.port
  }

  volumes {
    volume_name    = docker_volume.donnees.name
    container_path = "/data"
  }

  env = [
    "QUICHE_BANNIERE=${var.banniere}",
    "QUICHE_PAIEMENT_CLE_API=${var.paiement_cle_api}",
  ]
}
