terraform {
  required_providers {
    forgejo = {
      source = "svalabs/forgejo"
      version = "1.7.1"
    }
    vault = {
      source = "hashicorp/vault"
      version = "5.14.0"
    }
  }
}
