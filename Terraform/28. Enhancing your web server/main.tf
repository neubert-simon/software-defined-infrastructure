module "cloud-init" {
  source = "../Modules/CloudInit"
  configs = [
    module.ssh.ssh_config[module.server.serverName_g01],
    file("nginx.yaml")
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

  depends_on = [module.server, module.hetzner, module.ssh, module.firewall]
}
