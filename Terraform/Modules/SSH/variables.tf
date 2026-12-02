variable "serverNames" {
  type = set(string) # Using a set guarantees unique names, which can be used as map keys later
  description = "Set of server names"
}