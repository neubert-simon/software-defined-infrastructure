resource "dns_a_record_set" "a_records" {
  for_each = var.a_records

  zone      = "${each.value.zone}."
  name      = each.value.name
  addresses = each.value.addresses
  ttl       = each.value.ttl
}

locals {
  cname_records = flatten([
    for record in var.cname_records : [
      for alias in record.aliases : {
        alias = alias == null ? "" : alias
        zone  = record.zone
        cname = record.cname
        ttl   = record.ttl
      }
    ]
  ])
}

resource "dns_cname_record" "aliases" {
  for_each = {
    for record in local.cname_records :
      "${record.alias}.${record.zone}" => record
  }

  zone  = "${each.value.zone}."
  cname = "${each.value.cname}.${each.value.zone}."
  name  = each.value.alias
  ttl   = each.value.ttl
}
