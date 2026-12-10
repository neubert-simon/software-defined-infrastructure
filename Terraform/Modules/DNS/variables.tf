# A records
variable "a_records" {
  type = map(object({
    zone      = string
    name      = string
    addresses = list(string)
    ttl       = number
  }))
  description = "A-record information mapped to a unique name. Pass the zone argument without a trailing dot!"
}

# Aliases (CNAME records)
variable "cname_records" {
  type = list(object({
    aliases = set(string)
    zone    = string
    cname   = string
    ttl     = number
  }))
  description = "Information for [multiple] CNAME-records mapped to their server name. Pass the zone argument without a trailing dot!"
}
