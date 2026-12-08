output "common_names" {
  value = {
    for ip, names in {
      for entry in flatten([
        for record in dns_a_record_set.a_records : [
          for ip in record.addresses : {
            ip   = ip
            name = record.name == null ? trimsuffix(record.zone, ".") : trimsuffix("${record.name}.${record.zone}", ".")
          }
        ]
      ]) : entry.ip => entry.name...
    } : ip => toset(names)
  }
  description = "DNS common names mapped to their respective IP"
}
