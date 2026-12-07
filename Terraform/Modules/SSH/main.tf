module "config" { source = "../Conf" }

resource "tls_private_key" "hosts" {
  count  = var.serverCount
  algorithm = "ED25519"
}
