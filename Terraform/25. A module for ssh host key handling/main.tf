#SSH config
module "ssh" {
  source      = "../Modules/SSH"
  serverNames = toset([module.server.serverName_g01])
}

# Set up the default server
resource "hcloud_server" "g01" {
  name        = module.server.serverName_g01
  image       = module.server.serverImage
  server_type = module.server.serverType
  location    = module.server.serverLocation

  firewall_ids = [module.firewall.firewallID]
  ssh_keys     = module.hetzner.authorizedKeys

  user_data  = module.ssh.ssh_config[module.server.serverName_g01]
  depends_on = [module.server, module.hetzner, module.ssh, module.firewall]
}

#SSH wrapper
module "ssh_wrapper" {
  source    = "../Modules/SshKnownHosts"
  moduleDir = abspath(path.module)
  bin       = module.config.bin

  user             = module.config.loginUserName
  user_private_key = module.config.pk

  servers = tomap({
    (module.server.serverName_g01) = {
      commonName = hcloud_server.g01.ipv4_address
      publicKey  = module.ssh.host_public_keys[module.server.serverName_g01]
    }
  })
}
