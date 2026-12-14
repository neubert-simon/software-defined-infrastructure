locals {
  # String constants
  gateway  = "gateway"
  internal = "internal"

  servers = {
    "gateway" = {
      ip         = var.gatewayIP
      commonName = "${local.gateway}.${var.zone}"
      template = file("templates/apt-cache.yaml")
    },
    "internal" = {
      ip         = var.internalIP
      commonName = "${local.internal}.${var.zone}"
      template = templatefile("templates/client.yaml", {
        gatewayIP = var.gatewayIP
      })
    }
  }
}

module "cloud-init" {
  for_each = local.servers
  source   = "../Modules/CloudInit"
  configs = compact([
    module.ssh.ssh_config[each.key],
    templatefile("templates/hosts.yaml", {
      hosts = tomap({
        for name, server in local.servers :
        server.ip => server.commonName
      })
    }),
    each.value.template
  ])
}

# Network
resource "hcloud_network" "privateNet" {
  name     = "Private network"
  ip_range = "10.0.0.0/8"
}

resource "hcloud_network_subnet" "privateSubnet" {
  network_id   = hcloud_network.privateNet.id
  type         = "cloud"
  network_zone = "eu-central"
  ip_range     = "10.0.1.0/24"
}

resource "hcloud_network_route" "gateway" {
  network_id  = hcloud_network.privateNet.id
  destination = "0.0.0.0/0"
  gateway     = var.gatewayIP
}

# Servers
resource "hcloud_server" "gateway" {
  name        = local.gateway
  image       = module.server.serverImage
  server_type = module.server.serverType
  location    = module.server.serverLocation

  firewall_ids = [module.firewall.firewallID]
  ssh_keys = module.hetzner.authorizedKeys

  network {
    network_id = hcloud_network.privateNet.id
    ip         = var.gatewayIP
  }

  user_data = module.cloud-init[local.gateway].user-data
}

resource "local_file" "waitForProxy" {
  filename = "gen/waitForProxy.sh"
  content = templatefile("templates/waitForProxy.sh", {
    interface = var.gatewayIP
  })
}

resource "null_resource" "waitForProxy" {
  connection {
    type     = "ssh"
    user     = "devops"
    host_key = module.ssh.host_public_keys[local.gateway]
    agent    = "true"
    host     = hcloud_server.gateway.ipv4_address
  }
  provisioner "remote-exec" {
    script = local_file.waitForProxy.filename
  }
}

resource "hcloud_server" "internal" {
  name        = local.internal
  image       = module.server.serverImage
  server_type = module.server.serverType
  location    = module.server.serverLocation

  firewall_ids = [module.firewall.firewallID]
  ssh_keys = module.hetzner.authorizedKeys

  public_net {
    ipv4_enabled = false
    ipv6_enabled = false
  }
  network {
    network_id = hcloud_network.privateNet.id
    ip         = var.internalIP
  }

  user_data = module.cloud-init[local.internal].user-data
  depends_on = [null_resource.waitForProxy]
}

module "dns" {
  source = "../Modules/DNS"
  a_records = tomap({
    "gateway" = {
      zone = var.zone
      name = local.gateway
      addresses = [hcloud_server.gateway.ipv4_address]
      ttl  = var.ttl
    }
  })
  cname_records = []
}