locals {
  # String constants
  gateway  = "gateway"
  internal = "internal"

  servers = {
    "gateway" = {
      ipAndNetmask = var.gatewayIP
      commonName   = "${local.gateway}.${var.zone}"
    },
    "internal" = {
      ipAndNetmask = var.internalIP
      commonName   = "${local.internal}.${var.zone}"
    }
  }
}

module "cloud-init" {
  for_each = local.servers
  source   = "../Modules/CloudInit"
  configs = [module.ssh.ssh_config[each.key],
    templatefile("templates/hosts.yaml", {
      hosts = tomap({
        for name, server in local.servers :
        server.ipAndNetmask => server.commonName
        if name != each.key
      })
    })
  ]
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
resource "hcloud_primary_ip" "gatewayIP" {
  name     = "gatwewayIP"
  type     = "ipv4"
  location = module.server.serverLocation
}

resource "hcloud_server" "gateway" {
  name        = local.gateway
  image       = module.server.serverImage
  server_type = module.server.serverType
  location    = module.server.serverLocation

  firewall_ids = [module.firewall.firewallID]
  ssh_keys     = module.hetzner.authorizedKeys

  public_net {
    ipv4 = hcloud_primary_ip.gatewayIP.id
  }
  network {
    network_id = hcloud_network.privateNet.id
    ip         = var.gatewayIP
  }

  user_data = module.cloud-init[local.gateway].user-data
}

resource "hcloud_server" "internal" {
  name        = local.internal
  image       = module.server.serverImage
  server_type = module.server.serverType
  location    = module.server.serverLocation

  firewall_ids = [module.firewall.firewallID]
  ssh_keys     = module.hetzner.authorizedKeys

  public_net {
    ipv4_enabled = false
    ipv6_enabled = false
  }
  network {
    network_id = hcloud_network.privateNet.id
    ip         = var.internalIP
  }

  user_data = module.cloud-init[local.internal].user-data
}

module "dns" {
  source = "../Modules/DNS"
  a_records = tomap({
    "gateway" = {
      zone      = var.zone
      name      = local.gateway
      addresses = [hcloud_server.gateway.ipv4_address]
      ttl       = var.ttl
    }
  })
  cname_records = []
}
