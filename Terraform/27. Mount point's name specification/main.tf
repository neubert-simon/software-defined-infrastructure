resource "hcloud_volume" "volume" {
  name      = "volume1"
  size      = 10
  automount = false
  format    = "xfs"
  location  = module.server.serverLocation

  depends_on = [module.server]
}

module "cloud-init" {
  source = "../Modules/CloudInit"
  configs = [
    module.ssh.ssh_config,
    templatefile("templates/mount.yaml", {
      device     = hcloud_volume.volume.linux_device
      volumename = hcloud_volume.volume.name
      format     = hcloud_volume.volume.format
    })
  ]
}

# Local file to validate the output, not used in actual server creation
resource "local_file" "user-data" {
  filename = "gen/out.yaml"
  content = module.cloud-init.user-data
}

resource "hcloud_server" "g01" {
  name        = module.server.serverName_g01
  image       = module.server.serverImage
  server_type = module.server.serverType
  location    = module.server.serverLocation

  firewall_ids = [module.firewall.firewallID]
  ssh_keys     = module.hetzner.authorizedKeys

  user_data = module.cloud-init.user-data

  depends_on = [module.hetzner, module.firewall, module.cloud-init]
}

resource "hcloud_volume_attachment" "g01" {
  server_id = hcloud_server.g01.id
  volume_id = hcloud_volume.volume.id
  automount = false

  depends_on = [hcloud_server.g01, hcloud_volume.volume]
}
