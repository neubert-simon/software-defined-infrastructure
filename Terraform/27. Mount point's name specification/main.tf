resource "hcloud_volume" "volume" {
  name      = "volume1"
  size      = 10
  automount = false
  format    = "xfs"
  location  = module.server.serverLocation

  depends_on = [module.server]
}

resource "local_file" "mount-config" {
  filename = "gen/mount-config.yaml"
  content  = templatefile("templates/mount.yaml", {
    device     = hcloud_volume.volume.linux_device
    volumename = hcloud_volume.volume.name
    format     = hcloud_volume.volume.format
  })

  depends_on = [hcloud_volume.volume]
}

resource "local_file" "cloud-config" {
  filename = "gen/cloud-config.yaml"
  content = templatefile("templates/cloud-init.yaml", {
    ssh   = module.ssh.ssh_config
    mount = local_file.mount-config.content
  })

  depends_on = [module.ssh, local_file.mount-config]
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

resource "local_file" "out" {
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
  #user_data = local_file.cloud-config.content

  depends_on = [module.hetzner, module.firewall, local_file.cloud-config]
}

resource "hcloud_volume_attachment" "g01" {
  server_id = hcloud_server.g01.id
  volume_id = hcloud_volume.volume.id
  automount = false

  depends_on = [hcloud_server.g01, hcloud_volume.volume]
}
