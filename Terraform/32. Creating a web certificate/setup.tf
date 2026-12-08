# Register the provider
terraform {
  required_providers {
    acme = {
      source  = "vancluever/acme"
      version = "~> 2.23.2"
    }
  }
  required_version = ">= 1.5"
}

# Load the common configuration
module "config" { source = "../Modules/Conf" }