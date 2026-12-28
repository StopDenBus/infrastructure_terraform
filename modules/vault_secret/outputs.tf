output "data" {
    value     = data.vault_kv_secret_v2.this.data
    sensitive = true
}
