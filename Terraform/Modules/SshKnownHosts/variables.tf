variable "servers" {
  description = "Common name (or IP) and public keys of server mapped to it's name"
  type = map(object({
    commonName = string
    publicKey  = string
  }))
}

variable "user" {
  description = "User to log in as on the server"
  type        = string
}

variable "user_private_key" {
  description = "Private key file to authenticate via ssh with"
  type        = string
  sensitive   = true
  nullable    = true
}

variable "moduleDir" {
  description = "Absolute path to the module directory"
  type        = string
}

variable "bin" {
  description = "Filepath to bin directory on $PATH"
  type        = string
}
