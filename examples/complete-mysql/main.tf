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

# Supplied by the caller at apply time (e.g. `TF_VAR_app_admin_password=... terraform apply`,
# or piped from an existing secrets manager entry) — never hardcoded here.
variable "app_admin_password" {
  description = "Password for the app_admin user, supplied by the caller"
  type        = string
  sensitive   = true
}

module "mysql" {
  source = "../.."

  project_id       = "example-project"
  instance_name    = "example-complete-mysql-001"
  database_version = "MYSQL_8_0"
  region           = "europe-west1"

  tier                = "db-custom-4-16384"
  availability_type   = "REGIONAL"
  disk_size_gb        = 100
  disk_type           = "PD_SSD"
  enable_backups      = true
  deletion_protection = true

  # Placeholder: self link of an existing VPC with Private Service Access
  # configured for Cloud SQL, e.g. the output of a VPC module.
  private_network = "projects/example-project/global/networks/example-vpc"

  databases = ["app", "reporting"]

  database_flags = {
    max_connections = "200"
    slow_query_log  = "on"
    long_query_time = "2"
  }

  users = {
    # Caller-supplied password.
    app_admin = {
      password = var.app_admin_password
    }
    # No password supplied: the module generates one via random_password.
    app_readonly = {}
    reporting    = {}
  }
}

output "instance_connection_name" {
  value = module.mysql.instance_connection_name
}

output "private_ip_address" {
  value = module.mysql.private_ip_address
}

output "generated_user_passwords" {
  value     = module.mysql.generated_user_passwords
  sensitive = true
}
