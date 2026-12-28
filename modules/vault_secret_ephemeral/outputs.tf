output "data" {
    value     = ephemeral.vault_kv_secret_v2.this.data
    sensitive = true
    ephemeral = true
}
