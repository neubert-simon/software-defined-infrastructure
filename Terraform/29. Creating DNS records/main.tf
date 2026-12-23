provider "dns" {
  update {
    server        = var.dnsServer
    key_name      = var.keyName
    key_algorithm = var.keyAlgorithm
    key_secret    = var.dns_secret
  }
}

resource "dns_a_record_set" "workhorse" {
  zone      = "${var.dnsZone}."
  name      = var.serverName
  addresses = [var.serverIp]
  ttl       = var.ttl
}

resource "dns_a_record_set" "g01_record" {
  zone      = "${var.dnsZone}."
  addresses = [var.serverIp]
  ttl       = var.ttl
}

resource "dns_cname_record" "aliases" {
  for_each = setsubtract(var.serverAliases, toset([var.serverName]))
  zone     = "${var.dnsZone}."
  cname    = "${dns_a_record_set.workhorse.name}.${var.dnsZone}."
  name     = each.key
  ttl      = var.ttl
}
