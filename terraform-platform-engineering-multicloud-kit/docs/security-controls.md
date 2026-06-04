# Security Controls

## Credential Management

| Requirement | Implementation |
|---|---|
| No static credentials | OIDC / Workload Identity Federation |
| No secrets in state | `sensitive = true` + secret manager data sources |
| No secrets in Git | `.gitignore` enforces `.tfstate`, `*.hcl` exclusions |
| No secrets in vars | Secret managers only — never `terraform.tfvars` |

## Mandatory Security Scans

All code must pass before apply:

| Tool | Check Type | Block On |
|---|---|---|
| `tflint` | Syntax & best practices | Any error |
| `checkov` | Security policies | HIGH, CRITICAL |
| `tfsec` | Security policies | HIGH, CRITICAL |

## IAM Least Privilege

- No wildcard `*` in resource ARNs for production policies
- Separate IAM role per service workload
- CI/CD roles scoped to specific repo + branch via OIDC conditions

## State Security

- Remote backend only — no local state in shared environments
- State encryption at rest mandatory
- State locking enabled — no concurrent applies
- State backend access restricted by IAM policy

## Network Security

- Private networking by default
- No public IP or public endpoint without explicit justification
- Security groups and NSGs follow least-privilege rules
- No `0.0.0.0/0` ingress without documented exception
