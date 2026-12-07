output "ssh_config" {
  description = "SSH config file content mapped by public key index"

  value = tomap({
    for number, key in tls_private_key.hosts :
    number => templatefile("${path.module}/templates/ssh.yaml", {
      host_ed25519_private = key.private_key_openssh
      host_ed25519_public  = key.public_key_openssh
      devopsUsername       = module.config.loginUserName
      ssh_authorized_keys  = module.config.authorizedKeys
    })
  })
}

output "host_public_keys" {
  description = "TLS public keys in order of creation"
  value       = [for key in tls_private_key.hosts : key.public_key_openssh]
}
