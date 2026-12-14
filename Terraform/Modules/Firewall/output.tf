output "firewallID" {
  description = "Firewall ID"
  type        = string
  value       = hcloud_firewall.firewall.id
}