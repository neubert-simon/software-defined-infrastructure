# Provider
variable "dnsServer" {
  type        = string
  description = "The DNS server that will be used to register DNS records"
}

variable "keyName" {
  type        = string
  description = "The key name"
}

variable "keyAlgorithm" {
  type        = string
  description = "The key algorithm used to generate the DNS key"
}

# User
variable "dns_secret" {
  type        = string
  sensitive   = true
  description = "DNS secret"
}

variable "serverIp" {
  type        = string
  description = "The server IP the common names should resolve to"
}

variable "dnsZone" {
  type        = string
  description = "The DNS zone apex"
}

variable "ttl" {
  type    = number
  description = "Time to live for the DNS records"
  default = 10
}

variable "serverName" {
  type        = string
  description = "The server name that will be used in the record"
}

variable "serverAliases" {
  type = set(string)
  description = "Set of server aliases that will be used to create CNAME records"
}