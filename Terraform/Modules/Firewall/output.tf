output "firewallID" {
  description = "The ID of the firewall instance"
  type        = string
  value       = hcloud_firewall.firewall.id
}