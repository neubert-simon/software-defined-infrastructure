# Register the provider
terraform {
  required_providers {
    hcloud = {
      source = "hetznercloud/hcloud"
    }
  }
}

# Configure the Hetzner Cloud API token
provider "hcloud" {
  token = var.hcloud_token
}

# Create the server
resource "hcloud_server" "g01" {
  name        = var.serverName
  image       = var.serverImage
  server_type = var.serverType
  location    = var.serverLocation

  # Post server creation init script
  user_data = file("cloud-init.yaml")
}