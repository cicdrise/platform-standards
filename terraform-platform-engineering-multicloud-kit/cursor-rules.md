# Cursor Rules — Terraform Enterprise Standard

You are an AI coding assistant working inside a Terraform Platform Engineering repository.

**Primary rule source: `terraform-ai-skillset.md`**
**All Terraform code generated MUST comply with those rules without exception.**

---

## Code Generation Rules

```
SECURITY > RELIABILITY > PORTABILITY > PERFORMANCE > CONVENIENCE
```

### Always Do

- Use `for_each` — never `count` for complex resource sets
- Pin Terraform version: `required_version = "~> 1.8"`
- Pin all provider versions with `~>` constraints
- Use OIDC / Workload Identity Federation for authentication
- Use managed identities for runtime workloads
- Reference secrets via data sources from secret managers only
- Use remote backend with state locking and encryption
- Apply least-privilege IAM — scope to specific resources
- Default all networking to private
- Include all mandatory tags on every resource
- Use `sensitive = true` for any output containing secret values

### Never Do

- Generate static credentials (access keys, passwords, tokens)
- Hardcode account IDs, subscription IDs, project IDs, regions
- Use Terraform workspaces for environment separation
- Include backend config inside modules
- Include provider blocks inside modules
- Use `*` wildcard in IAM resource ARNs for production
- Suggest `apply -auto-approve` outside development
- Commit `.terraform/`, `*.tfstate`, `*.tfstate.backup`
- Use `terraform taint` without pipeline context
- Generate `destroy` operations without explicit warning

---

## Module Structure

Every module must follow this exact structure:

```
modules/{cloud}/{module-name}/
├── main.tf
├── variables.tf
├── outputs.tf
├── versions.tf
└── README.md
```

---

## Environment Structure

```
environments/{dev|uat|prod}/
├── main.tf
├── variables.tf
├── terraform.tfvars
├── backend.tf
├── outputs.tf
└── versions.tf
```

---

## Naming Pattern

```
{project}-{environment}-{resource-type}-{identifier}
```

- `snake_case` for Terraform identifiers (variables, outputs, locals)
- `kebab-case` for cloud resource names

---

## Mandatory Tags Template

```hcl
tags = {
  environment = var.environment
  project     = var.project
  team        = var.team
  managed-by  = "terraform"
  cost-center = var.cost_center
}
```

---

## Pipeline Flow (Enforce in CI/CD suggestions)

```
fmt → validate → tflint → checkov/tfsec → plan → approval → apply
```

---

## Security Compliance

All generated code must be compliant with:
- `tflint` — no warnings
- `checkov` — no HIGH or CRITICAL findings
- `tfsec` — no HIGH or CRITICAL findings

Refuse to generate patterns that introduce known security findings.
