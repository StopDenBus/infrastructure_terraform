variable host {
    type = string
}

variable private_key {
    type = string
    default = "~/.ssh/id_ed25519"
}

variable port {
    type = number
    default = 22
}

variable user {
    type = string
    default = "root"
}

variable "vault_address" {
    type    = string
    default = "https://vault.gusek.info"
}

variable "alloy_push_secret_mount" {
    type    = string
    default = "secrets"
}

variable "alloy_push_secret_name" {
    type    = string
    default = "kubernetes/monitoring/push"
}

variable "alloy_push_secret_key" {
    type    = string
    default = "key"
}

variable "alloy_push_username" {
    type    = string
    default = "alloy"
}

variable "alloy_prometheus_url" {
    type    = string
    default = "https://prometheus.apps.gusek.info/api/v1/write"
}

variable "alloy_loki_url" {
    type    = string
    default = "https://loki.apps.gusek.info/loki/api/v1/push"
}

variable "alloy_apt_key_url" {
    type    = string
    default = "https://apt.grafana.com/gpg.key"
}

variable "alloy_apt_url" {
    type    = string
    default = "https://apt.grafana.com"
}

variable "alloy_scrape_interval" {
    type    = string
    default = "60s"
}

variable "alloy_journal_max_age" {
    type    = string
    default = "12h"
}

# Additional config appended to config.alloy, e.g. further log files to collect
variable "alloy_additional_configuration" {
    type    = string
    default = ""
}

# Files that are not world readable but must be read by alloy (read access is granted via ACL)
variable "alloy_read_acl_files" {
    type    = list(string)
    default = []
}
