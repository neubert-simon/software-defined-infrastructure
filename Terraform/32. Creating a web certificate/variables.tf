# Provider
variable "server" {
  type        = string
  description = "DNS server that will be used to register the DNS records"
}

variable "keyName" {
  type        = string
  description = "DNS Key name"
}

variable "keyAlgorithm" {
  type        = string
  description = "Key algorithm used to create the DNS key"
}

# User
variable "dns_secret" {
  type        = string
  sensitive   = true
  description = "DNS secret"
}

variable "zone" {
  type        = string
  description = "The zone for the common names"
}
