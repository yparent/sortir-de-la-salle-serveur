variable "passphrase_etat" {
  description = "Phrase de passe qui chiffre le fichier d'état. 16 caractères minimum. Jamais dans Git."
  type        = string
  sensitive   = true
}

variable "type_serveur" {
  description = "Type d'instance Scaleway. Liste à jour : scw instance server-type list"
  type        = string
}

variable "ip_admin" {
  description = "Ton IP publique, au format CIDR (ex. 203.0.113.10/32). Seule autorisée en SSH."
  type        = string
}
