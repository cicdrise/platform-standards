# Terraform AI Skillset Standard (Enterprise v1.0)

This document is the SINGLE SOURCE OF TRUTH for all Terraform-related AI-generated code.

All AI tools (GitHub Copilot, Cursor, Claude, ChatGPT, CI generators) MUST follow these rules strictly.

If any instruction conflicts with convenience, performance, or readability:
→ SECURITY > RELIABILITY > PORTABILITY > PERFORMANCE > CONVENIENCE

---

# 1. CORE PRINCIPLES

Every Terraform implementation MUST follow:

- Security-first infrastructure design
- CI/CD-only execution for production environments
- No manual changes to production infrastructure
- No static credentials anywhere
- Multi-cloud support (AWS, Azure, GCP)
- Environment isolation via separate state per environment
- Reusable, stateless modules
- Least-privilege IAM by default
- Private networking by default

---

# 2. CREDENTIAL & IDENTITY RULES (CRITICAL)

- NEVER use static credentials (access keys, secret keys, passwords, service account JSON)
- MUST use OIDC federation for CI/CD pipelines:
  - AWS: OIDC with GitHub Actions / Azure DevOps
  - Azure: Workload Identity Federation
  - GCP: Workload Identity Federation
- MUST use managed identity / instance role for runtime workloads
- NEVER store credentials in:
  - Terraform files
  - Terraform state
  - Environment variables in plain text in CI config
  - Git repository

---

# 3. SECRET MANAGEMENT RULES (CRITICAL)

- NEVER hardcode secrets in any `.tf` file
- NEVER store secrets in Terraform state (mark as `sensitive = true`)
- MUST use platform secret managers:
  - AWS: AWS Secrets Manager or SSM Parameter Store
  - Azure: Azure Key Vault
  - GCP: GCP Secret Manager
- Reference secrets via data sources at runtime only
- NEVER pass secrets as Terraform module input variables in plain text

---

# 4. STATE MANAGEMENT RULES

- Remote backend is MANDATORY for all environments
- Each environment MUST have isolated state:
  - Separate bucket/container per environment
  - State locking MUST be enabled
- NEVER use local backend for any shared or production environment
- State encryption MUST be enabled at rest
- NEVER commit `.tfstate` or `.tfstate.backup` files to Git
- Backend configuration MUST be injected at init time, not hardcoded

Approved backends:
- AWS: S3 + DynamoDB (locking)
- Azure: Azure Storage Account + Blob
- GCP: GCS Bucket

---

# 5. EXECUTION RULES

- Terraform MUST be executed via CI/CD pipelines for all non-development work
- NO manual `terraform apply` in staging, uat, preprod, or production
- Mandatory pipeline flow:

  fmt → validate → lint (tflint) → security scan (checkov/tfsec) → plan → approval gate → apply

- `terraform plan` output MUST be saved and used for `terraform apply` (plan file)
- Local execution is allowed ONLY for development testing with non-production state
- Destroy operations MUST require explicit approval and separate pipeline trigger

---

# 6. ENVIRONMENT RULES

- Use `environments/` directory structure — NOT Terraform workspaces
- Allowed environments:
  - `dev` — development, local testing allowed
  - `uat` — CI/CD only, shared testing
  - `prod` — CI/CD only, approval gate required
- Each environment directory contains:
  - `main.tf` — root module calls
  - `variables.tf` — input declarations
  - `terraform.tfvars` — non-sensitive values only
  - `backend.tf` — backend configuration (or injected at init)
  - `outputs.tf` — environment outputs
  - `versions.tf` — provider and Terraform version pins

---

# 7. MODULE RULES

Every module MUST contain:

- `main.tf` — resource definitions
- `variables.tf` — all input variable declarations with descriptions and types
- `outputs.tf` — all output declarations with descriptions
- `versions.tf` — required Terraform and provider versions
- `README.md` — module documentation with usage example

Every module MUST NOT contain:

- Backend configuration
- Environment-specific logic
- Hardcoded values (region, account IDs, names)
- Provider configuration blocks (provider is caller's responsibility)
- Credentials of any kind

Module requirements:

- MUST be stateless
- MUST be reusable across environments and clouds where possible
- MUST declare all variable types explicitly
- MUST use `description` on all variables and outputs
- MUST pin provider versions with `~>` constraints

---

# 8. NAMING CONVENTION RULES

All resource names MUST follow:

```
{project}-{environment}-{resource-type}-{identifier}
```

Examples:
- `myapp-prod-vpc-main`
- `myapp-dev-rg-platform`
- `myapp-uat-bucket-tfstate`

Variables:
- Use `snake_case` for all variable and output names
- Use `snake_case` for local values
- Use `kebab-case` for cloud resource names

Files:
- `main.tf`, `variables.tf`, `outputs.tf`, `versions.tf`, `backend.tf`
- No other naming patterns allowed

---

# 9. TAGGING STANDARDS (MANDATORY)

All cloud resources MUST include these tags/labels:

| Tag Key | Value |
|---|---|
| `environment` | `dev` / `uat` / `prod` |
| `project` | project name |
| `team` | owning team |
| `managed-by` | `terraform` |
| `cost-center` | cost center code |

Implement via default tags at provider level where supported.

---

# 10. NETWORKING RULES

- Default to private networking for all resources
- No public IP or public endpoint unless explicitly required and documented
- VPC/VNet peering MUST be used for cross-service communication
- Security groups / NSGs MUST use least-privilege rules
- No `0.0.0.0/0` ingress rules unless for specific load balancers with documented justification

---

# 11. IAM RULES

- MUST use least-privilege IAM policies
- NEVER use wildcard `*` in resource ARNs/IDs for production policies
- NEVER attach `AdministratorAccess` or equivalent to workload identities
- Use separate IAM roles per service/workload
- Use resource-based policies where available
- CI/CD pipeline IAM roles MUST be scoped to specific repository and branch

---

# 12. MULTI-CLOUD RULES

- AWS, Azure, and GCP modules MUST follow the same directory and file structure
- Core module logic MUST be cloud-agnostic where possible
- Cloud-specific logic MUST be isolated to provider-specific modules
- No vendor lock-in in shared/abstract modules
- Provider aliases MUST be used for multi-region deployments

---

# 13. SECURITY SCANNING RULES

All Terraform code MUST pass:

- `tflint` — syntax and best practice linting
- `checkov` OR `tfsec` — security policy scanning
- No HIGH or CRITICAL findings allowed to proceed to apply
- Scan MUST run in CI/CD before plan stage

---

# 14. VERSIONING RULES

- Terraform version MUST be pinned in `versions.tf`:
  ```hcl
  required_version = "~> 1.8"
  ```
- All provider versions MUST be pinned with `~>` constraints
- Module source versions MUST be pinned (no `latest` or unpinned refs)
- Use `.terraform.lock.hcl` and commit it to Git

---

# 15. FORBIDDEN PATTERNS

The following are STRICTLY FORBIDDEN:

- `terraform workspace` for environment separation
- Local backend in non-development environments
- `depends_on` overuse (use explicit resource references instead)
- Inline `provider` blocks inside modules
- `count` for complex resource differentiation (use `for_each`)
- Hardcoded account IDs, subscription IDs, project IDs
- `terraform taint` without CI/CD pipeline execution
- `terraform apply -auto-approve` in non-development environments
- Committing `.terraform/` directory
- Committing `*.tfstate` files

---

# 16. AI BEHAVIOR RULES

When generating Terraform code, AI MUST:

- Default to private networking
- Default to least-privilege IAM
- Use OIDC/managed identity — never static credentials
- Use `for_each` over `count` for resource sets
- Always include `description` on variables and outputs
- Always include required tags
- Always pin provider and Terraform versions
- Always use remote backend
- Warn before generating any `destroy` or deletion logic
- Prefer module calls over inline resource definitions
- Never generate `*` wildcards in IAM resource scope for production

---

# 17. GOLDEN RULE

Terraform code is ONLY valid if it is:

- Secure by default
- Stateless in modules
- Remotely backed
- CI/CD executable
- Cloud portable
- Production deployable without manual intervention
