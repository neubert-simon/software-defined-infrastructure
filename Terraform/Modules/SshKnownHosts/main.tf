resource "local_file" "known_hosts" {
  for_each = var.servers

  content         = join(" ", [each.value.commonName, each.value.publicKey])
  filename        = "gen/${each.key}/known_hosts"
  file_permission = "644"
}

resource "local_file" "ssh_script" {
  for_each = var.servers

  content = templatefile("${path.module}/templates/ssh.sh", {
    ip        = each.value.commonName
    user      = var.user
    pk        = var.user_private_key
    exDir     = var.moduleDir
    serverDir = each.key
  })
  filename        = "${var.bin}/ssh${each.key}"
  file_permission = "755"
}

resource "local_file" "scp_script" {
  for_each = var.servers

  content = templatefile("${path.module}/templates/scp.sh", {
    ip        = each.value.commonName
    pk        = var.user_private_key
    exDir     = var.moduleDir
    serverDir = each.key
  })
  filename        = "${var.bin}/scp${each.key}"
  file_permission = "755"
}
