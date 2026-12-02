module "config" { source = "../Conf" }

resource "tls_private_key" "hosts" {
  for_each  = var.serverNames
  algorithm = "ED25519"
}
