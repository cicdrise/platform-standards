# Architecture Overview

## Multi-Cloud Platform Engineering — Terraform Standard

---

## Environment Isolation Model

Each environment has its own isolated Terraform state, provider credentials, and infrastructure.
Terraform workspaces are NOT used — environments are separated by directory.

```
environments/
├── dev/    → isolated state, OIDC credentials, dev infrastructure
├── uat/    → isolated state, OIDC credentials, shared test infrastructure
└── prod/   → isolated state, OIDC credentials, production infrastructure
```

---

## State Backend Architecture

| Environment | Backend | State Locking |
|---|---|---|
| AWS | S3 + DynamoDB | DynamoDB table |
| Azure | Azure Blob Storage | Blob lease |
| GCP | GCS Bucket | GCS object versioning |

State is encrypted at rest. Separate bucket/container per environment.

---

## CI/CD Execution Flow

```
Developer PR
     │
     ▼
fmt → validate → tflint → checkov/tfsec
     │
     ▼ (on PR merge / branch trigger)
Terraform Plan (OIDC auth, saved plan artifact)
     │
     ▼ (approval gate required for prod)
Terraform Apply (from saved plan — no re-plan)
```

No manual apply to production is permitted.

---

## Authentication Model

| Platform | Method |
|---|---|
| AWS | OIDC via GitHub Actions / Azure DevOps |
| Azure | Workload Identity Federation |
| GCP | Workload Identity Federation |

Static credentials are never used in any environment.

---

## Module Reuse Pattern

Modules are cloud-specific and reusable across environments.
Environment configuration calls modules — modules contain no environment logic.

```
environments/prod/main.tf
    └── calls → modules/aws/networking
    └── calls → modules/aws/iam
    └── calls → modules/azure/networking
```

---

## Naming Convention

```
{project}-{environment}-{resource-type}-{identifier}
```

Examples:
- `myapp-prod-vpc-main`
- `myapp-dev-rg-platform`
- `myapp-uat-snet-app`
