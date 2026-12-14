# Provider
variable "dnsServer" {
  type        = string
  description = "DNS server"
}

variable "keyName" {
  type        = string
  description = "Key name"
}

variable "keyAlgorithm" {
  type        = string
  description = "Key name"
}

# User
variable "dns_secret" {
  type        = string
  sensitive   = true
  description = "DNS secret"
}

variable "zone" {
  type        = string
  description = "The server IP"
}

variable "ttl" {
  type        = number
  description = "The TTL for the created DNS records"
}

variable "gatewayIP" {
	type = string
}

variable "internalIP" {
	type = string
}