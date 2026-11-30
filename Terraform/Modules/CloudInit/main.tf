data "cloudinit_config" "configs" {
  gzip          = false
  base64_encode = false

  dynamic "part" {
    for_each = var.configs

    content {
      content  = part.value
      merge_type   = "list(append)+dict(no_replace,recurse_list)"
    }
  }
}