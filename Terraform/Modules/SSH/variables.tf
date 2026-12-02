variable "serverNames" {
  # Using a set guarantees unique names, which can be used as map keys later
  type        = set(string)
  description = "Set of server names"
}
