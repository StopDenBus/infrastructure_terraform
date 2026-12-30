locals {
  root_path     = "pki_root"
  wishlist_path = "pki_wishlist"
}

resource "vault_mount" "root" {
  path                  = local.root_path
  type                  = "pki"
  description           = "Root CA"
  max_lease_ttl_seconds = 315360000
}

resource "vault_pki_secret_backend_root_cert" "root" {
  backend     = vault_mount.root.path
  type        = "internal"
  common_name = "gusek.info Root CA"
  ttl         = "87600h"
  format      = "pem"
  key_type    = "ec"
  key_bits    = 384
}

resource "vault_pki_secret_backend_config_urls" "root" {
  backend                 = vault_mount.root.path
  issuing_certificates    = ["${var.address}/v1/${local.root_path}/ca"]
  crl_distribution_points = ["${var.address}/v1/${local.root_path}/crl"]
}

resource "vault_mount" "wishlist" {
  path                  = local.wishlist_path
  type                  = "pki"
  description           = "Intermediate CA for wishlist mTLS"
  max_lease_ttl_seconds = 157680000
}

resource "vault_pki_secret_backend_intermediate_cert_request" "wishlist" {
  backend     = vault_mount.wishlist.path
  type        = "internal"
  common_name = "gusek.info wishlist Intermediate CA"
  key_type    = "ec"
  key_bits    = 384
}

resource "vault_pki_secret_backend_root_sign_intermediate" "wishlist" {
  backend     = vault_mount.root.path
  csr         = vault_pki_secret_backend_intermediate_cert_request.wishlist.csr
  common_name = "gusek.info wishlist Intermediate CA"
  ttl         = "43800h"
  format      = "pem_bundle"

  depends_on = [vault_pki_secret_backend_root_cert.root]
}

resource "vault_pki_secret_backend_intermediate_set_signed" "wishlist" {
  backend     = vault_mount.wishlist.path
  certificate = vault_pki_secret_backend_root_sign_intermediate.wishlist.certificate_bundle
}

resource "vault_pki_secret_backend_config_urls" "wishlist" {
  backend                 = vault_mount.wishlist.path
  issuing_certificates    = ["${var.address}/v1/${local.wishlist_path}/ca"]
  crl_distribution_points = ["${var.address}/v1/${local.wishlist_path}/crl"]

  depends_on = [vault_pki_secret_backend_intermediate_set_signed.wishlist]
}

resource "vault_pki_secret_backend_role" "wishlist_frontend" {
  backend            = vault_mount.wishlist.path
  name               = "wishlist-frontend"
  ttl                = "86400"
  max_ttl            = "259200"
  key_type           = "ec"
  key_bits           = 256
  allow_any_name     = false
  allowed_domains    = ["wishlist-frontend"]
  allow_bare_domains = true
  allow_subdomains   = false
  allow_ip_sans      = false
  enforce_hostnames  = false
  server_flag        = false
  client_flag        = true
  require_cn         = true

  depends_on = [vault_pki_secret_backend_intermediate_set_signed.wishlist]
}

resource "vault_pki_secret_backend_role" "wishlist_gateway" {
  backend            = vault_mount.wishlist.path
  name               = "wishlist-gateway"
  ttl                = "86400"
  max_ttl            = "259200"
  key_type           = "ec"
  key_bits           = 256
  allow_any_name     = false
  allowed_domains    = ["wishlist-gateway"]
  allow_bare_domains = true
  allow_subdomains   = false
  allow_ip_sans      = false
  enforce_hostnames  = false
  server_flag        = false
  client_flag        = true
  require_cn         = true

  depends_on = [vault_pki_secret_backend_intermediate_set_signed.wishlist]
}

resource "vault_pki_secret_backend_role" "wishlist_backend" {
  backend        = vault_mount.wishlist.path
  name           = "wishlist-backend"
  ttl            = "2592000"
  max_ttl        = "2592000"
  key_type       = "ec"
  key_bits       = 256
  allow_any_name = false
  allowed_domains = [
    "wishlist-backend.wishlist.svc.cluster.local",
    "wishlist-backend.apps.gusek.info",
  ]
  allow_bare_domains = true
  allow_subdomains   = false
  allow_ip_sans      = false
  enforce_hostnames  = true
  server_flag        = true
  client_flag        = false
  require_cn         = false

  depends_on = [vault_pki_secret_backend_intermediate_set_signed.wishlist]
}

resource "vault_pki_secret_backend_role" "wishlist_developer" {
  backend           = vault_mount.wishlist.path
  name              = "wishlist-developer"
  ttl               = "28800"
  max_ttl           = "86400"
  key_type          = "ec"
  key_bits          = 256
  allow_any_name    = true
  allow_ip_sans     = false
  enforce_hostnames = false
  server_flag       = false
  client_flag       = true
  require_cn        = true

  depends_on = [vault_pki_secret_backend_intermediate_set_signed.wishlist]
}
