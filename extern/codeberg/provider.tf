# The vault token is read from the VAULT_TOKEN environment variable
provider "vault" {
    address = var.vault_address
}

provider "forgejo" {
    host      = var.codeberg_base_url
    api_token = module.codeberg_secret.data[var.codeberg_secret_key]
}
