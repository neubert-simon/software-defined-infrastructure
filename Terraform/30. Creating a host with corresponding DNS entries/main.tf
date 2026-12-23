module "cloud-init" {
  source = "../Modules/CloudInit"
  configs = [
    module.ssh.ssh_config[module.server.serverName_g01],
    file("templates/nginx.yaml")
  ]
}

provider "dns" {
  update {
    server        = var.dnsServer
    key_name      = var.keyName
    key_algorithm = var.keyAlgorithm
    key_secret    = var.dns_secret
  }
}

# Set up the default server
resource "hcloud_server" "g01" {
  name        = module.server.serverName_g01
  image       = module.server.serverImage
  server_type = module.server.serverType
  location    = module.server.serverLocation

  firewall_ids = [module.firewall.firewallID]
  ssh_keys     = module.hetzner.authorizedKeys

  user_data = module.cloud-init.user-data
}

module "dns" {
  source = "../Modules/DNS"
  a_records = tomap({
    (module.server.serverName_g01) = {
      zone      = var.zone
      name      = var.serverName
      addresses = [hcloud_server.g01.ipv4_address]
      ttl       = var.ttl
    }
  })
  cname_records = []
}
