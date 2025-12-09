terraform {
  required_version = ">=1.13.3"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 3.50, < 7.6.0"
    }

    google-beta = {
      source  = "hashicorp/google-beta"
      version = ">= 4.48, < 7.12.0"
    }
  }
}
