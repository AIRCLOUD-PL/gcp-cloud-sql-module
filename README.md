<p align="center">
  <a href="https://aircloud.com.pl"><img src=".github/assets/banner.png" alt="AIRCLOUD: DevOps, cloud and AI engineering" width="100%"></a>
</p>

# gcp-cloud-sql-module

**GCP Cloud SQL Terraform module — parameterised, google 8.x, CI-validated.**

[![CI](https://github.com/AIRCLOUD-PL/gcp-cloud-sql-module/actions/workflows/ci.yml/badge.svg)](https://github.com/AIRCLOUD-PL/gcp-cloud-sql-module/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Release](https://img.shields.io/github/v/release/AIRCLOUD-PL/gcp-cloud-sql-module?sort=semver)](https://github.com/AIRCLOUD-PL/gcp-cloud-sql-module/releases)

Enterprise-grade GCP Cloud SQL module (MySQL or PostgreSQL) with sane security defaults out of the box.

## Features

✅ **Sane Defaults** - Deletion protection, automated backups and point-in-time recovery enabled by default
✅ **Encrypted Connections** - `ssl_mode = "ENCRYPTED_ONLY"` enforced by default
✅ **Private Networking** - Optional private IP via an existing VPC; falls back to a public IP when not set
✅ **No Hardcoded Passwords** - Auto-generates user passwords with `random_password` when the caller doesn't supply one; every password-related input/output is `sensitive = true`
✅ **Databases & Users** - Declarative `databases` list and `users` map, with custom `database_flags`
✅ **CI-Validated** - `terraform validate`, `terraform fmt`, security scanning on every change

## Usage

Pin the module to a release tag:

```hcl
module "postgres" {
  source = "git::https://github.com/AIRCLOUD-PL/gcp-cloud-sql-module.git?ref=v1.0.0"

  # required inputs
  project_id       = "..."
  instance_name    = "..."
  database_version = "POSTGRES_15"
  region           = "..."
}
```

All inputs and outputs are listed in the generated reference below ([Inputs](#inputs), [Outputs](#outputs)). Worked examples live in [`examples/`](examples/).

### Basic Example (auto-generated password)

```hcl
module "postgres" {
  source = "git::https://github.com/AIRCLOUD-PL/gcp-cloud-sql-module.git?ref=v1.0.0"

  project_id       = "my-gcp-project"
  instance_name    = "my-postgres-001"
  database_version = "POSTGRES_15"
  region           = "europe-west1"

  databases = ["app"]

  # No password supplied: the module generates one via random_password.
  users = {
    app = {}
  }
}

# Retrieve the generated password right after apply and move it into a
# secrets manager — see Security Features below.
output "generated_user_passwords" {
  value     = module.postgres.generated_user_passwords
  sensitive = true
}
```

### Complete Example (private networking, backups, custom flags)

```hcl
module "mysql" {
  source = "git::https://github.com/AIRCLOUD-PL/gcp-cloud-sql-module.git?ref=v1.0.0"

  project_id       = "my-gcp-project"
  instance_name    = "my-mysql-001"
  database_version = "MYSQL_8_0"
  region           = "europe-west1"

  tier               = "db-custom-4-16384"
  availability_type  = "REGIONAL"
  disk_size_gb       = 100
  enable_backups     = true

  private_network = module.vpc.network_self_link

  databases = ["app", "reporting"]

  database_flags = {
    max_connections = "200"
  }

  users = {
    app_admin    = { password = var.app_admin_password } # caller-supplied, sensitive variable
    app_readonly = {}                                     # auto-generated
  }
}
```

See [`examples/basic-postgres`](examples/basic-postgres) and [`examples/complete-mysql`](examples/complete-mysql) for full runnable configurations.

## Security Features

- **No hardcoded passwords** — this module never generates or hardcodes a database password as a plain literal, including in its own examples. Each entry in `users` may supply its own `password`; when it doesn't (`password = null`, the default), the module creates a `random_password` resource for that user instead.
- **Sensitive by design** — `var.users[*].password` and `output.generated_user_passwords` are both marked `sensitive = true`, so Terraform redacts them from CLI output and plan diffs.
- **Get generated passwords out of state** — a module-generated password lives in Terraform state once created, and Terraform has no built-in way to redact it there. As an operational practice (not something this module can enforce), run `terraform output -json generated_user_passwords` right after `apply` and move the value into a secrets manager (GCP Secret Manager, 1Password, etc.) rather than leaving it to sit unencrypted in state/backups long-term.
- **Private networking** — set `private_network` to the self link of an existing VPC (with Private Service Access configured for Cloud SQL) to give the instance a private IP only. Leaving it `null` gives the instance a public IP instead: quicker to wire up for a sandbox, but the endpoint is then reachable from the internet, gated only by `ssl_mode` and any authorized networks you add — prefer private networking beyond throwaway environments.
- **Encrypted connections** — `ip_configuration.ssl_mode` is fixed to `"ENCRYPTED_ONLY"`, rejecting unencrypted client connections regardless of network path.
- **Deletion protection** — `deletion_protection` (Terraform-level) and `settings.deletion_protection_enabled` (API-level) both default to `true`; an instance must be deliberately un-protected before it can be destroyed.
- **Backups & point-in-time recovery** — `enable_backups` (default `true`) turns on daily automated backups and point-in-time recovery together.

## Version

Current version: **v1.0.0**

## License

MIT

## Reference

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.5.0 |
| <a name="requirement_google"></a> [google](#requirement\_google) | ~> 8.0 |
| <a name="requirement_random"></a> [random](#requirement\_random) | ~> 3.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_google"></a> [google](#provider\_google) | 8.12.0 |
| <a name="provider_random"></a> [random](#provider\_random) | 3.9.1 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [google_sql_database.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/sql_database) | resource |
| [google_sql_database_instance.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/sql_database_instance) | resource |
| [google_sql_user.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/sql_user) | resource |
| [random_password.user](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/password) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_availability_type"></a> [availability\_type](#input\_availability\_type) | Availability type: "ZONAL" (single zone, cheaper) or "REGIONAL" (high availability, replicated across zones) | `string` | `"ZONAL"` | no |
| <a name="input_database_flags"></a> [database\_flags](#input\_database\_flags) | Map of Cloud SQL database flags to set on the instance, e.g. { max\_connections = "100" } | `map(string)` | `{}` | no |
| <a name="input_database_version"></a> [database\_version](#input\_database\_version) | Database engine and version, e.g. "POSTGRES\_15", "POSTGRES\_16", "POSTGRES\_17", "MYSQL\_8\_0" or "MYSQL\_8\_4" | `string` | n/a | yes |
| <a name="input_databases"></a> [databases](#input\_databases) | Names of the google\_sql\_database resources to create on the instance | `list(string)` | `[]` | no |
| <a name="input_deletion_protection"></a> [deletion\_protection](#input\_deletion\_protection) | Prevent the instance from being destroyed via Terraform (and, independently, via the API's own deletion\_protection\_enabled setting). Defaults to true as a safety net for production instances; set to false deliberately (e.g. in short-lived dev/test environments) before an instance is meant to be destroyed. | `bool` | `true` | no |
| <a name="input_disk_size_gb"></a> [disk\_size\_gb](#input\_disk\_size\_gb) | Disk size for the instance, in GB | `number` | `20` | no |
| <a name="input_disk_type"></a> [disk\_type](#input\_disk\_type) | Disk type for the instance: "PD\_SSD" or "PD\_HDD" | `string` | `"PD_SSD"` | no |
| <a name="input_enable_backups"></a> [enable\_backups](#input\_enable\_backups) | Enable automated daily backups and point-in-time recovery for the instance | `bool` | `true` | no |
| <a name="input_instance_name"></a> [instance\_name](#input\_instance\_name) | Name of the Cloud SQL instance | `string` | n/a | yes |
| <a name="input_private_network"></a> [private\_network](#input\_private\_network) | Self link of the VPC network to attach via private IP (e.g. output of a VPC module, with an active Private Service Access connection). When null, the instance gets a public IP instead: simpler to wire up, but the database endpoint is then reachable from the internet (still gated by ip\_configuration/ssl and any authorized networks) — set this for anything beyond a throwaway sandbox. | `string` | `null` | no |
| <a name="input_project_id"></a> [project\_id](#input\_project\_id) | GCP project ID in which the Cloud SQL instance will be created | `string` | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | GCP region for the Cloud SQL instance, e.g. "europe-west1" | `string` | n/a | yes |
| <a name="input_tier"></a> [tier](#input\_tier) | Machine tier for the instance, e.g. "db-custom-2-4096" (2 vCPU, 4096 MB RAM) or a predefined tier such as "db-f1-micro" | `string` | `"db-custom-2-4096"` | no |
| <a name="input_users"></a> [users](#input\_users) | Map of database users to create, keyed by username. When an entry's password is null, a random password is generated for it via the random\_password resource (see outputs.generated\_user\_passwords) instead of ever hardcoding one. | <pre>map(object({<br/>    password = optional(string)<br/>  }))</pre> | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_generated_user_passwords"></a> [generated\_user\_passwords](#output\_generated\_user\_passwords) | Map, keyed by username, of passwords auto-generated by this module for users whose password was not supplied. Empty string for users whose password was supplied by the caller. Retrieve this via `terraform output -json generated_user_passwords` into a secrets manager immediately after apply; do not leave generated secrets sitting unencrypted in state/backups long-term (this module cannot enforce that part itself). |
| <a name="output_instance_connection_name"></a> [instance\_connection\_name](#output\_instance\_connection\_name) | Connection name of the Cloud SQL instance, in project:region:instance format (used by the Cloud SQL Auth Proxy / connectors) |
| <a name="output_instance_id"></a> [instance\_id](#output\_instance\_id) | ID of the Cloud SQL instance |
| <a name="output_private_ip_address"></a> [private\_ip\_address](#output\_private\_ip\_address) | Private IP address of the instance (empty when private\_network is not set) |
| <a name="output_public_ip_address"></a> [public\_ip\_address](#output\_public\_ip\_address) | Public IP address of the instance (empty when private\_network is set and the instance has no public IP) |
<!-- END_TF_DOCS -->

---

## Part of the AIRCLOUD GCP module catalog

Browse all modules with usage snippets in the [module catalog](https://aircloud-pl.github.io/) or on [github.com/AIRCLOUD-PL](https://github.com/AIRCLOUD-PL). Built and maintained by [AIRCLOUD](https://aircloud.com.pl): DevOps, cloud and AI engineering. Need a hand with GCP landing zones or platform engineering? See [aircloud.com.pl/consulting](https://aircloud.com.pl/consulting).
