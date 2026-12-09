# Provider
variable "server" {
  type = string
  description = "The DNS server"
}

variable "keyName" {
  type = string
  description = "The key name"
}

variable "keyAlgorithm" {
  type = string
  description = "The key algorithm"
}

# User
variable "dns_secret" {
  type = string
  sensitive = true
  description = "Your DNS secret"
}

variable "serverIp" {
  type        = string
  description = "The server IP the common names should resolve to"
}

variable "dnsZone" {
  type        = string
  description = "The DNS zone apex"
}

variable "serverName" {
  type        = string
  description = "The server name that will be used in the record"
}

variable "serverAliases" {
  type        = set(string)
  description = "Set of server aliases that will be used to create CNAME records"
}