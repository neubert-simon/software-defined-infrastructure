# Register the provider
terraform {
  required_providers {
    dns = {
      source = "hashicorp/dns"
    }
  }
  required_version = ">= 1.5"
}
