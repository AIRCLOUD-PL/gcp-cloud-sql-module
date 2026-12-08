/**
 * # GCP Cloud SQL Module
 *
 * GCP Cloud SQL instance (MySQL or PostgreSQL) with databases and users,
 * with sane enterprise defaults.
 *
 * ## Features
 * - Deletion protection enabled by default
 * - Automated backups and point-in-time recovery enabled by default
 * - Encrypted connections enforced by default (`ssl_mode = "ENCRYPTED_ONLY"`)
 * - Optional private IP via an existing VPC (falls back to public IP when not set)
 * - Never hardcodes a password: user passwords are either supplied by the
 *   caller as a sensitive variable, or auto-generated with `random_password`
 */

resource "google_sql_database_instance" "this" {
  name                = var.instance_name
  project             = var.project_id
  region              = var.region
  database_version    = var.database_version
  deletion_protection = var.deletion_protection

  settings {
    tier                        = var.tier
    availability_type           = var.availability_type
    disk_size                   = var.disk_size_gb
    disk_type                   = var.disk_type
    deletion_protection_enabled = var.deletion_protection

    backup_configuration {
      enabled                        = var.enable_backups
      start_time                     = "02:00"
      point_in_time_recovery_enabled = var.enable_backups
    }

    ip_configuration {
      ipv4_enabled    = var.private_network == null
      private_network = var.private_network
      ssl_mode        = "ENCRYPTED_ONLY"
    }

    dynamic "database_flags" {
      for_each = var.database_flags
      content {
        name  = database_flags.key
        value = database_flags.value
      }
    }
  }
}

resource "google_sql_database" "this" {
  for_each = toset(var.databases)

  name     = each.value
  project  = var.project_id
  instance = google_sql_database_instance.this.name
}

# Only generate a random password for users who did not supply their own.
resource "random_password" "user" {
  for_each = { for username, user in var.users : username => user if user.password == null }

  length           = 20
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

resource "google_sql_user" "this" {
  for_each = var.users

  name     = each.key
  project  = var.project_id
  instance = google_sql_database_instance.this.name
  password = coalesce(each.value.password, try(random_password.user[each.key].result, null))
}
