output "ip_publique" {
  description = "IP publique du serveur, à mettre dans l'inventaire Ansible de la case 07."
  value       = scaleway_instance_ip.quiche.address
}
