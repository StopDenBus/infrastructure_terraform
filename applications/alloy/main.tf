locals {
  config = join("\n", compact([
    trimspace(templatefile("${path.module}/config.alloy.tftpl", {
      scrape_interval = var.alloy_scrape_interval
      prometheus_url  = var.alloy_prometheus_url
      loki_url        = var.alloy_loki_url
      username        = var.alloy_push_username
      journal_max_age = var.alloy_journal_max_age
    })),
    trimspace(var.alloy_additional_configuration),
    "",
  ]))
}

# Push token, stored in vault
module "alloy_push_secret" {
    source = "../../modules/vault_secret"

    mount = var.alloy_push_secret_mount
    name  = var.alloy_push_secret_name
}

# Grafana apt repository
data "http" "grafana_gpg" {
    url = var.alloy_apt_key_url
}

resource "system_file" "grafana_gpg" {
    path    = "/etc/apt/keyrings/grafana.asc"
    content = data.http.grafana_gpg.response_body
}

resource "system_file" "grafana_sources" {
    path    = "/etc/apt/sources.list.d/grafana.sources"
    content = <<EOT
Types: deb
URIs: ${var.alloy_apt_url}
Suites: stable
Components: main
Signed-By: /etc/apt/keyrings/grafana.asc
EOT

    depends_on = [
        system_file.grafana_gpg,
    ]
}

resource "linux_script" "apt_update" {
    lifecycle_commands {
        create = "apt-get update"
        read   = "md5sum /etc/apt/sources.list.d/grafana.sources | cut -d' ' -f1"
        update = "apt-get update"
        delete = "true"
    }

    triggers = {
        sources = system_file.grafana_sources.md5sum
        key     = system_file.grafana_gpg.md5sum
    }
}

# Install alloy
resource "system_packages_apt" "alloy" {
    package {
        name = "alloy"
    }

    depends_on = [
        linux_script.apt_update,
    ]
}

resource "system_packages_apt" "acl" {
    count = length(var.alloy_read_acl_files) > 0 ? 1 : 0

    package {
        name = "acl"
    }

    depends_on = [
        linux_script.apt_update,
    ]
}

resource "linux_script" "alloy_read_acl" {
    for_each = toset(var.alloy_read_acl_files)

    lifecycle_commands {
        create = "setfacl -m u:alloy:r \"$FILE\""
        read   = "getfacl -p \"$FILE\" | grep -x 'user:alloy:r--'"
        update = "setfacl -m u:alloy:r \"$FILE\""
        delete = "setfacl -x u:alloy \"$FILE\" || true"
    }

    environment = {
        FILE = each.key
    }

    depends_on = [
        system_packages_apt.alloy,
        system_packages_apt.acl,
    ]
}

# The package ships a default config, therefore overwrite is required
resource "linux_file" "alloy_config" {
    path      = "/etc/alloy/config.alloy"
    mode      = "644"
    overwrite = true
    content   = local.config

    depends_on = [
        system_packages_apt.alloy,
    ]
}

resource "system_file" "alloy_push_password" {
    path    = "/etc/alloy/push-password"
    mode    = 640
    user    = "root"
    group   = "alloy"
    content = module.alloy_push_secret.data[var.alloy_push_secret_key]

    depends_on = [
        system_packages_apt.alloy,
    ]
}

resource "system_service_systemd" "alloy" {
    name    = "alloy"
    enabled = true
    status  = "started"

    restart_on = [
        md5(local.config),
        system_file.alloy_push_password.md5sum,
    ]

    depends_on = [
        linux_file.alloy_config,
        system_file.alloy_push_password,
        linux_script.alloy_read_acl,
    ]
}
