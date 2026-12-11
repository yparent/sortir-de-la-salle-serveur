variable "passphrase_etat" {
  description = "Phrase de passe qui chiffre le fichier d'état. 16 caractères minimum. Jamais dans Git."
  type        = string
  sensitive   = true
}

variable "paiement_cle_api" {
  description = "Clé API du prestataire de paiement."
  type        = string
  sensitive   = true
}

variable "port" {
  description = "Port de la boutique sur la machine."
  type        = number
  default     = 8000
}

variable "banniere" {
  description = "Message affiché en haut de la boutique."
  type        = string
  default     = "Livraison en 24h partout en Lorraine"
}
