variable "hcloud_token" {
  description = "Hetzner API token"
  type        = string
  nullable    = false
  sensitive   = true
}

variable "serverName" {
  description = "Server name"
  type        = string
  default     = "g01"
}

variable "serverImage" {
  description = "Server image"
  type        = string
  default     = "debian-13"
}

variable "serverType" {
  description = "Server type"
  type        = string
  default     = "cx23"
}

variable "serverLocation" {
  description = "Server location"
  type        = string
  default     = "nbg1"
}
