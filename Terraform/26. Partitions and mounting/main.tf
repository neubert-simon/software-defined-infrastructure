resource "local_file" "cloud-config" {
  filename = "gen/cloud-config.yaml"
  content = templatefile("templates/cloud-init.yaml", {
    ssh   = module.ssh.ssh_config[module.server.serverName_g01]
    mount = file("templates/mount.yaml")
  })
}

resource "hcloud_server" "g01" {
  name        = module.server.serverName_g01
  image       = module.server.serverImage
  server_type = module.server.serverType
  location    = module.server.serverLocation

  firewall_ids = [module.firewall.firewallID]
  ssh_keys     = module.hetzner.authorizedKeys

  user_data = local_file.cloud-config.content
}

resource "hcloud_volume" "volume" {
  name      = "volume1"
  size      = 10
  server_id = hcloud_server.g01.id
  automount = true
  format    = "xfs"
}
