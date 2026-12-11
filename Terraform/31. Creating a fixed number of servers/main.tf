module "cloud-init" {
  source = "../Modules/CloudInit"
  count  = var.serverCount

  configs = [
    module.ssh.ssh_config[tostring(count.index)], #TODO document this change to string
    file("templates/nginx.yaml")
  ]
}

resource "hcloud_server" "servers" {
  count       = var.serverCount
  name        = "${var.serverBaseName}-${count.index + 1}"
  image       = module.server.serverImage
  server_type = module.server.serverType
  location    = module.server.serverLocation

  firewall_ids = [module.firewall.firewallID]
  ssh_keys     = module.hetzner.authorizedKeys

  user_data = module.cloud-init[count.index].user-data
}

module "dns" {
  source = "../Modules/DNS"

  count = length(hcloud_server.servers)

  a_records = tomap({
    (hcloud_server.servers[count.index].name) = {
      zone      = var.zone
      name      = hcloud_server.servers[count.index].name
      addresses = [hcloud_server.servers[count.index].ipv4_address]
      ttl       = var.ttl
    }
  })
  cname_records = []
}
