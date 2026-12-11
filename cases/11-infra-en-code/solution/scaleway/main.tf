# Case 11 · Exemple cloud : le serveur de Quiche & Clic chez Scaleway.
# Validé avec tofu validate, mais NON déployé lors de la préparation de la case.
# Avant tout apply : vérifie les noms d'offre et d'image dans la doc du provider. Ça coûte de l'argent.
#
#   export SCW_ACCESS_KEY=... SCW_SECRET_KEY=... SCW_DEFAULT_PROJECT_ID=...
#   export TF_VAR_passphrase_etat="..." TF_VAR_type_serveur="..." TF_VAR_ip_admin="203.0.113.10/32"
#   tofu init && tofu plan

terraform {
  required_version = ">= 1.10"

  required_providers {
    scaleway = {
      source  = "scaleway/scaleway"
      version = "~> 2.94"
    }
  }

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

provider "scaleway" {
  zone   = "fr-par-1"
  region = "fr-par"
}

resource "scaleway_instance_ip" "quiche" {}

# Le pare-feu en code : SSH depuis ton IP seulement, le web pour tout le monde.
resource "scaleway_instance_security_group" "quiche" {
  name                    = "quiche-prod"
  inbound_default_policy  = "drop"
  outbound_default_policy = "accept"

  inbound_rule {
    action   = "accept"
    port     = 22
    ip_range = var.ip_admin
  }

  inbound_rule {
    action = "accept"
    port   = 80
  }

  inbound_rule {
    action = "accept"
    port   = 443
  }
}

resource "scaleway_instance_server" "quiche" {
  name              = "quiche-prod-02"
  type              = var.type_serveur
  image             = "ubuntu_noble"
  ip_id             = scaleway_instance_ip.quiche.id
  security_group_id = scaleway_instance_security_group.quiche.id
  tags              = ["quiche", "prod", "gere-par-opentofu"]
}
