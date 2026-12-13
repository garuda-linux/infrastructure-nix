terraform {
  required_version = ">= 1.10, < 2.0"

  required_providers {
    gitlab = {
      source  = "gitlabhq/gitlab"
      version = "19.6.0"
    }
    sops = {
      source  = "carlpett/sops"
      version = "1.4.1"
    }
    sops = {
      source  = "carlpett/sops"
      version = "1.4.1"
    }
  }
}
