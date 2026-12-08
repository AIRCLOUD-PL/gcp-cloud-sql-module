terraform {
  required_version = ">= 1.5.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 8.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

provider "google" {
  project = "example-project"
}

module "postgres" {
  source = "../.."

  project_id       = "example-project"
  instance_name    = "example-basic-postgres-001"
  database_version = "POSTGRES_15"
  region           = "europe-west1"

  databases = ["app"]

  # No password supplied: the module generates one via random_password.
  # Retrieve it with `terraform output -json generated_user_passwords`
  # and move it into a secrets manager right away.
  users = {
    app = {}
  }

  # Defaults: ZONAL availability, 20 GB PD_SSD, deletion_protection on,
  # backups + point-in-time recovery on, public IP (no private_network set),
  # encrypted-only connections.
}

output "instance_connection_name" {
  value = module.postgres.instance_connection_name
}

output "generated_user_passwords" {
  value     = module.postgres.generated_user_passwords
  sensitive = true
}
