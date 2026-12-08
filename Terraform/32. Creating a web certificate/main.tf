provider "acme" {
  server_url = "https://acme-v02.api.letsencrypt.org/directory"
  # server_url = "https://acme-staging-v02.api.letsencrypt.org/directory"
}

resource "tls_private_key" "private_key" {
  algorithm = "RSA"
}

resource "acme_registration" "reg" {
  account_key_pem = tls_private_key.private_key.private_key_pem
  email_address   = module.config.email
}

resource "acme_certificate" "certificate" {
  account_key_pem           = acme_registration.reg.account_key_pem
  common_name               = var.zone
  subject_alternative_names = ["*.${var.zone}"]
  dns_challenge {
    provider = "rfc2136"
    config = {
      RFC2136_NAMESERVER     = var.server
      RFC2136_TSIG_ALGORITHM = var.keyAlgorithm
      RFC2136_TSIG_KEY       = var.keyName
      RFC2136_TSIG_SECRET    = var.dns_secret
    }
  }
}

# Local files
resource "local_sensitive_file" "pk_pem" {
  filename = "gen/private.pem"
  content  = acme_certificate.certificate.private_key_pem
}

resource "local_file" "cert_pem" {
  filename = "gen/certificate.pem"
  content  = "${acme_certificate.certificate.certificate_pem}${acme_certificate.certificate.issuer_pem}"
}
