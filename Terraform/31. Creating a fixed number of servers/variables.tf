# Provider
variable "server" {
  type = string
  description = "DNS server"
}

variable "keyName" {
  type = string
  description = "Key name"
}

variable "keyAlgorithm" {
  type = string
  description = "Key name"
}


# User
variable "dns_secret" {
  type = string
  sensitive = true
  description = "DNS secret"
}

variable "serverCount" {
  type = number
  description = "Number of servers that should be created"
}

variable "serverBaseName" {
  type = string
  description = "Base name of the server instances"
}

variable "zone" {
  type        = string
  description = "The server IP"
}

variable "ttl" {
  type = number
  description = "The TTL for the created DNS records"
}

variable "serverName" {
  type        = string
  description = "The server name"
}

variable "serverAliases" {
  type        = set(string)
  description = "Set of server aliases"
}