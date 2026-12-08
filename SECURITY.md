# Security Policy

## Supported Versions

We actively support the following versions with security updates:

| Version | Supported          |
| ------- | ------------------ |
| 1.x.x   | :white_check_mark: |
| < 1.0   | :x:                |

## Reporting a Vulnerability

If you discover a security vulnerability in this Terraform module, please report it to our security team.

### How to Report

1. **Do not create a public GitHub issue** for security vulnerabilities
2. Email security@aircloud.pl with details
3. Include:
   - Description of the vulnerability
   - Steps to reproduce
   - Potential impact
   - Suggested fix (if any)

### Response Timeline

- **Initial Response**: Within 24 hours
- **Vulnerability Assessment**: Within 72 hours
- **Fix Development**: Within 1-2 weeks for critical issues
- **Public Disclosure**: After fix is deployed

## Security Best Practices

This module implements several security best practices:

- **No hardcoded passwords**: the module never generates or hardcodes a database password as a plain literal, including in its own examples. When a caller does not supply a password for a `google_sql_user`, one is generated with the `random_password` resource.
- **Sensitive by design**: every password-related variable and output (`users[*].password`, `generated_user_passwords`) is marked `sensitive = true`.
- **Encrypted connections**: `ip_configuration.ssl_mode` is set to `ENCRYPTED_ONLY` by default.
- **Deletion protection**: enabled by default, both at the Terraform level (`deletion_protection`) and the API level (`settings.deletion_protection_enabled`).
- **Backups and point-in-time recovery**: enabled by default via `enable_backups`.
- **Private networking**: set `private_network` to attach the instance to an existing VPC over private IP instead of exposing a public IP.
- **Compliance**: supports various compliance frameworks (CIS, NIST, etc.)

### Operational recommendation: get generated passwords out of state

Terraform state is the only place a module-generated password is stored in the clear once the `random_password` resource is created, and Terraform itself has no mechanism to redact it there. We recommend as an operational practice — not something this module enforces — that immediately after `apply` you run `terraform output -json generated_user_passwords`, write the value into your secrets manager (e.g. GCP Secret Manager, 1Password), and treat the copy in Terraform state as the thing you are rotating away from, not a long-term secret store. Encrypt your backend/state storage and restrict access to it accordingly.

## Security Scanning

We use automated tools to scan for vulnerabilities:

- **Checkov**: Infrastructure as Code security scanning
- **TFLint**: Terraform linting and best practices
- **Trivy**: Container and IaC vulnerability scanning

## Contact

For security-related questions: security@aircloud.pl
