output "user-data" {
  value = data.cloudinit_config.configs.rendered
}