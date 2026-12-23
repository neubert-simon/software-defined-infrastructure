# Register the provider
terraform {
  required_providers {
    hcloud = {
      source = "hetznercloud/hcloud"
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

# DNS
provider "dns" {
  update {
    server        = var.dnsServer
    key_name      = var.keyName
    key_algorithm = var.keyAlgorithm
    key_secret    = var.dns_secret
  }
}

# Firewall
module "firewall" {
  source = "../Modules/Firewall"
  rules  = ["ssh", "http"]
}

#SSH config
module "ssh" {
  source      = "../Modules/SSH"
  serverNames = [for num in range(var.serverCount) : tostring(num)]
}

#SSH wrapper
module "ssh_wrapper" {
  source = "../Modules/SshKnownHosts"
  count  = length(hcloud_server.servers)

  moduleDir        = abspath(path.module)
  bin              = module.config.bin
  user             = module.config.loginUserName
  user_private_key = module.config.pk

  servers = {
    (hcloud_server.servers[count.index].name) = {
      publicKey  = module.ssh.host_public_keys[count.index]
      commonName = one(module.dns[count.index].common_names[hcloud_server.servers[count.index].ipv4_address])
    }
  }
}
