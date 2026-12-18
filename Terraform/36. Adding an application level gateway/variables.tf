variable "zone" {
  type        = string
  description = "The zone that will be used to create /etc/hosts entries"
  default     = "sdi.hdm-stuttgart.cloud"
}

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