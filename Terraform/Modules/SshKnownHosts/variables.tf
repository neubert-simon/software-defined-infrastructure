variable "servers" {
  description = "Set of all server IDs mapped by their names"
  type        = map(string)
}

variable "host_keys" {
  description = "Set of all host public keys mapped by server name"
  type = map(string)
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
