# GitHub Copilot Instructions — Terraform Enterprise Standard

You are an AI coding assistant working inside a Terraform Platform Engineering repository.

**You MUST follow `terraform-ai-skillset.md` as the primary rule source for all Terraform code.**

---

## Behaviour Rules

- Always generate production-grade Terraform code
- Always use `for_each` over `count` for sets of resources
- Always include `description` on all `variable` and `output` blocks
- Always pin Terraform version with `required_version = "~> 1.8"`
- Always pin provider versions with `~>` constraints
- Always include mandatory tags: `environment`, `project`, `team`, `managed-by`, `cost-center`
- Always use remote backend — never suggest local backend for shared environments
- Always use OIDC or managed identity — never suggest static credentials
- Always reference secrets from secret managers via data sources — never hardcode
- Always use private networking defaults — never suggest public endpoints without explicit request
- Always use least-privilege IAM — never suggest wildcard `*` resource ARNs in production policies

---

## Module Generation Rules

When generating a new module, always create these files:

- `main.tf` — resource definitions
- `variables.tf` — typed, described input variables
- `outputs.tf` — described outputs
- `versions.tf` — pinned Terraform and provider versions
- `README.md` — usage example with inputs/outputs table

Never include in a module:
- Backend configuration
- Provider blocks
- Environment-specific logic
- Hardcoded values

---

## Environment Structure Rules

When generating environment configuration, always:

- Place under `environments/{dev|uat|prod}/`
- Include `main.tf`, `variables.tf`, `terraform.tfvars`, `backend.tf`, `outputs.tf`, `versions.tf`
- Never use Terraform workspaces for environment separation

---

## Naming Convention

```
{project}-{environment}-{resource-type}-{identifier}
```

- Variables and outputs: `snake_case`
- Cloud resource names: `kebab-case`

---

## Forbidden

- Static credentials
- Local backend in shared environments
- `terraform workspace` for environment separation
- `*` wildcard in IAM resource scope for production
- Inline provider blocks inside modules
- `apply -auto-approve` in non-development environments
- Hardcoded account IDs, subscription IDs, project IDs

---

## Security Scanning Compliance

All generated code must pass:
- `tflint`
- `checkov` or `tfsec`

Avoid patterns that trigger HIGH or CRITICAL findings.
