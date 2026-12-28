terraform {
  required_providers {
    http = {
      source = "hashicorp/http"
      version = "3.5.0"
    }
    linux = {
      source = "TelkomIndonesia/linux"
      version = "0.7.1"
    }
    system = {
      source = "neuspaces/system"
      version = "0.5.0"
    }
    vault = {
      source = "hashicorp/vault"
      version = "5.14.0"
    }
  }
}
