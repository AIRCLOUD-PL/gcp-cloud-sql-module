variable "project_id" {
  description = "GCP project ID in which the Cloud SQL instance will be created"
  type        = string
}

variable "instance_name" {
  description = "Name of the Cloud SQL instance"
  type        = string
}

variable "database_version" {
  description = "Database engine and version, e.g. \"POSTGRES_15\", \"POSTGRES_16\", \"POSTGRES_17\", \"MYSQL_8_0\" or \"MYSQL_8_4\""
  type        = string

  validation {
    condition = contains([
      "POSTGRES_14",
      "POSTGRES_15",
      "POSTGRES_16",
      "POSTGRES_17",
      "MYSQL_8_0",
      "MYSQL_8_4",
    ], var.database_version)
    error_message = "database_version must be one of the current-generation engine versions: POSTGRES_14, POSTGRES_15, POSTGRES_16, POSTGRES_17, MYSQL_8_0, MYSQL_8_4."
  }
}

variable "region" {
  description = "GCP region for the Cloud SQL instance, e.g. \"europe-west1\""
  type        = string
}

variable "tier" {
  description = "Machine tier for the instance, e.g. \"db-custom-2-4096\" (2 vCPU, 4096 MB RAM) or a predefined tier such as \"db-f1-micro\""
  type        = string
  default     = "db-custom-2-4096"
}

variable "availability_type" {
  description = "Availability type: \"ZONAL\" (single zone, cheaper) or \"REGIONAL\" (high availability, replicated across zones)"
  type        = string
  default     = "ZONAL"

  validation {
    condition     = contains(["ZONAL", "REGIONAL"], var.availability_type)
    error_message = "availability_type must be either \"ZONAL\" or \"REGIONAL\"."
  }
}

variable "disk_size_gb" {
  description = "Disk size for the instance, in GB"
  type        = number
  default     = 20
}

variable "disk_type" {
  description = "Disk type for the instance: \"PD_SSD\" or \"PD_HDD\""
  type        = string
  default     = "PD_SSD"

  validation {
    condition     = contains(["PD_SSD", "PD_HDD"], var.disk_type)
    error_message = "disk_type must be either \"PD_SSD\" or \"PD_HDD\"."
  }
}

variable "deletion_protection" {
  description = "Prevent the instance from being destroyed via Terraform (and, independently, via the API's own deletion_protection_enabled setting). Defaults to true as a safety net for production instances; set to false deliberately (e.g. in short-lived dev/test environments) before an instance is meant to be destroyed."
  type        = bool
  default     = true
}

variable "enable_backups" {
  description = "Enable automated daily backups and point-in-time recovery for the instance"
  type        = bool
  default     = true
}

variable "private_network" {
  description = "Self link of the VPC network to attach via private IP (e.g. output of a VPC module, with an active Private Service Access connection). When null, the instance gets a public IP instead: simpler to wire up, but the database endpoint is then reachable from the internet (still gated by ip_configuration/ssl and any authorized networks) — set this for anything beyond a throwaway sandbox."
  type        = string
  default     = null
}

variable "databases" {
  description = "Names of the google_sql_database resources to create on the instance"
  type        = list(string)
  default     = []
}

variable "users" {
  description = "Map of database users to create, keyed by username. When an entry's password is null, a random password is generated for it via the random_password resource (see outputs.generated_user_passwords) instead of ever hardcoding one."
  type = map(object({
    password = optional(string)
  }))
  default = {}
}

variable "database_flags" {
  description = "Map of Cloud SQL database flags to set on the instance, e.g. { max_connections = \"100\" }"
  type        = map(string)
  default     = {}
}
