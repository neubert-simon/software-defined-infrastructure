# Register the provider
terraform {
  required_providers {
    hcloud = {
      source = "hetznercloud/hcloud"
    }
    acme = {
      source  = "vancluever/acme"
      version = "~> 2.23.2"
    }
  }
}

# Configure the Hetzner Cloud API token
variable "hcloud_token" {
  description = "Hetzner API token"
  type        = string
  nullable    = false
  sensitive   = true
}

provider "hcloud" { token = var.hcloud_token }

# Load the common configuration
module "config" { source = "../Modules/Conf" }

module "server" { source = "../Modules/Server" }

module "hetzner" {
  source       = "../Modules/Hetzner"
  hcloud_token = var.hcloud_token
}

# Firewall
module "firewall" {
  source = "../Modules/Firewall"
  rules  = ["ssh", "http", "https"]
}

#SSH config
module "ssh" {
  source      = "../Modules/SSH"
  serverNames = [module.server.serverName_g01]
}

#SSH wrapper
module "ssh_wrapper" {
  source           = "../Modules/SshKnownHosts"
  moduleDir        = abspath(path.module)
  bin              = module.config.bin
  user             = module.config.loginUserName
  user_private_key = module.config.pk
  servers = {
    (module.server.serverName_g01) = {
      publicKey  = module.ssh.host_public_keys[module.server.serverName_g01]
      commonName = hcloud_server.g01.ipv4_address
    }
  }
}

#DNS
provider "dns" {
  update {
    server        = var.dnsServer
    key_name      = var.keyName
    key_algorithm = var.keyAlgorithm
    key_secret    = var.dns_secret
  }
}