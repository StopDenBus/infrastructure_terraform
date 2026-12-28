provider "linux" {
    host     = var.host
    port     = var.port
    user     = var.user
    private_key = file(var.private_key)
}

provider "system" {
    ssh {
        host = var.host
        port = var.port
        user = var.user
        private_key = file(var.private_key)
    }
}

# The vault token is read from the VAULT_TOKEN environment variable
provider "vault" {
    address = var.vault_address
}
