# Contributing to GCP Modules Validation

## 🤝 Welcome Contributors!

Thank you for your interest in contributing to our enterprise-grade GCP Terraform modules! This guide will help you get started.

## 📋 Prerequisites

- **Terraform**: >= 1.5.0
- **gcloud CLI**: Latest version
- **Git**: Latest version
- **Valid GCP project** with appropriate permissions

## 🏗️ Development Environment Setup

### 1. Clone the Repository
```bash
git clone https://github.com/AIRCLOUD-PL/gcp-cloud-sql-module.git
cd gcp-cloud-sql-module
```

### 2. Set Up GCP Credentials
```bash
# Method 1: gcloud CLI
gcloud auth login
gcloud auth application-default login
gcloud config set project "your-project-id"

# Method 2: Environment Variables / Service Account
export GOOGLE_PROJECT="your-project-id"
export GOOGLE_APPLICATION_CREDENTIALS="/path/to/service-account.json"
```

### 3. Test Environment
```bash
# Validate the module
terraform init -backend=false
terraform validate

# Validate an example
cd examples/basic-postgres
terraform init -backend=false
terraform validate
```

## 📝 Contribution Workflow

### 1. Create Feature Branch
```bash
git checkout -b feature/your-feature-name
```

### 2. Make Changes
- Follow our coding standards
- Add/update examples for new functionality
- Update documentation

### 3. Run Tests Locally
```bash
# Format
terraform fmt -recursive .

# Validate module
terraform init -backend=false
terraform validate

# Validate examples
cd examples/basic-postgres && terraform init -backend=false && terraform validate && cd ../..
cd examples/complete-mysql && terraform init -backend=false && terraform validate && cd ../..

# Regenerate docs
terraform-docs markdown table --config .terraform-docs.yml .
```

### 4. Submit Pull Request
- Fill out PR template completely
- Ensure all checks pass
- Request review from appropriate team

## 🎯 Types of Contributions

### 🐛 Bug Fixes
- Fix security vulnerabilities
- Resolve Terraform validation issues
- Improve example reliability

### ✨ New Features
- Add new GCP modules
- Enhance existing modules
- Improve security compliance

### 📚 Documentation
- Update README files
- Improve code comments
- Add usage examples

## 📐 Coding Standards

### Terraform Code
```hcl
# Use descriptive resource names
resource "google_sql_database_instance" "this" {
  name    = var.instance_name
  project = var.project_id
  region  = var.region

  # Always include security configurations
  deletion_protection = var.deletion_protection

  settings {
    tier = var.tier

    ip_configuration {
      ssl_mode = "ENCRYPTED_ONLY"
    }
  }
}
```

## 🔒 Security Guidelines

### Security Requirements
- ✅ Deletion protection and encrypted-only connections enabled by default
- ✅ Never generate or hardcode a database password as a plain literal — use `random_password` when the caller doesn't supply one
- ✅ Mark every password-related variable and output `sensitive = true`
- ✅ Support private IP via an existing VPC as the lower-exposure alternative to a public IP
- ✅ Follow Google Cloud security best practices

### Security Testing
- All modules must pass `terraform validate` and security compliance scans
- Regular vulnerability scanning required (Checkov, TFLint, Trivy)
- Security audit before major releases

## 📊 Module Structure

Each module must follow this structure:
```
gcp-cloud-sql-module/
├── main.tf              # Main resources
├── variables.tf         # Input variables
├── outputs.tf           # Output values
├── versions.tf          # Provider versions
├── README.md            # Module documentation
├── SECURITY.md          # Security considerations
├── examples/
│   ├── basic-postgres/  # Minimal usage example (auto-generated password)
│   └── complete-mysql/  # Private networking, backups, PITR, custom flags
└── .github/workflows/   # CI/CD pipeline
```

## 🧪 Testing Requirements

### Validation
- `terraform validate` must pass for the module root and every example
- `terraform fmt -recursive` must produce no diff
- `terraform-docs` output must be up to date in README.md

### Security Checks
- No secrets committed (run `gitleaks detect` before pushing)
- Compliance requirements documented in SECURITY.md

## 📋 Pull Request Checklist

Before submitting your PR, ensure:

- [ ] **Code Quality**
  - [ ] Terraform code validates successfully
  - [ ] `terraform fmt -recursive` produces no diff
  - [ ] Code follows style guidelines

- [ ] **Documentation**
  - [ ] README updated (if applicable)
  - [ ] Code comments added
  - [ ] Examples provided

- [ ] **Security**
  - [ ] Security review completed
  - [ ] No secrets in code (`gitleaks detect`)
  - [ ] Compliance requirements met

## 🏆 Contributor Levels

### 🌟 Contributor
- Submit PRs and issues
- Participate in discussions
- Help with documentation

### 👑 Maintainer
- Module ownership
- Release management
- Strategic planning

## 📜 Code of Conduct

We follow the [Contributor Covenant Code of Conduct](CODE_OF_CONDUCT.md). Please read and follow these guidelines to ensure a welcoming environment for all contributors.

## 📄 License

By contributing, you agree that your contributions will be licensed under the same license as this project (MIT).

---

**Happy Contributing!** 🎉

For questions or assistance, don't hesitate to reach out to our maintainers or open an issue.
