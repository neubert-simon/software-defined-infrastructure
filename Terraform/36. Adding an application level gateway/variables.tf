# DNS
variable "zone" {
  type        = string
  description = "The zone that will be used to create /etc/hosts entries"
  default     = "sdi.hdm-stuttgart.cloud"
}

variable "dnsServer" {
  type        = string
  description = "The DNS server that will be used to register DNS records"
}

variable "keyName" {
  type        = string
  description = "DNS key name"
}

variable "keyAlgorithm" {
  type        = string
  description = "The key algorithm used to generate the DNS key"
}

variable "dns_secret" {
  type        = string
  sensitive   = true
  description = "DNS secret"
}

variable "ttl" {
  type    = number
  default = 10
}
# Network

variable "networkRange" {
  type        = string
  description = "The private network IP address range"
  default     = "10.0.0.0/8"
}

variable "subnet" {
  type        = string
  description = "The subnet IP address range -> Must be a subset of networkRange"
  default     = "10.0.1.0/24"
}

variable "gatewayIP" {
  type        = string
  description = "The internal IP assigned to the gateway host"
  default     = "10.0.1.20"
}

variable "internalIP" {
  type        = string
  description = "The internal IP assigned to the internal host"
  default     = "10.0.1.30"
}