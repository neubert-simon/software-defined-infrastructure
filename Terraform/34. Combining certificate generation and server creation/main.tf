module "cloud-init" {
  source = "../Modules/CloudInit"
  configs = [
    module.ssh.ssh_config[module.server.serverName_g01],
    file("templates/nginx.yaml"),
    local_file.certs.content
  ]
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
    "apex" = {
      zone      = var.zone
      name      = null
      addresses = [hcloud_server.g01.ipv4_address]
      ttl       = var.ttl
    }
    "host" = {
      zone      = var.zone
      name      = var.serverName
      addresses = [hcloud_server.g01.ipv4_address]
      ttl       = var.ttl
    }
  })
  cname_records = [
    {
      aliases = setsubtract(var.serverAliases, toset([var.serverName]))
      zone    = var.zone
      cname   = var.serverName
      ttl     = var.ttl
  }]
}
