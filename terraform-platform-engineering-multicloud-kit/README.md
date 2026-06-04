# Terraform Platform Engineering Multicloud Kit

A production-grade, AI-ready Terraform standard for building secure, scalable, multi-cloud infrastructure.

This repository defines **how Terraform must be written, structured, secured, and executed across all projects** in the organization.

| Audience | Usage |
|---|---|
| Platform Engineers | Define and enforce org-wide IaC standards |
| DevOps / SRE | Integrate into CI/CD pipelines |
| Developers | Start new infrastructure from environment templates |
| AI Coding Tools | Copilot, Cursor, Claude — follow `terraform-ai-skillset.md` |

---

## 🎯 Purpose

This kit enforces:

- Security-first infrastructure design
- CI/CD-only execution for production
- No manual production changes
- No static credentials anywhere
- Multi-cloud support (AWS, Azure, GCP)
- Environment isolation (dev, uat, prod)
- Reusable, stateless modules
- AI-friendly structure (GitHub Copilot / Cursor compatible)

---

## 🧠 Core Principle

> Terraform is only executed via CI/CD pipeline. No manual apply in production.

If infrastructure is not reproducible, versionable, and pipeline-driven — **it is NOT compliant.**

---

## 📦 Repository Structure

```
terraform-platform-engineering-multicloud-kit/
│
├── terraform-ai-skillset.md              # Single source of truth for all Terraform rules
├── github-copilot-instructions.md        # GitHub Copilot AI instructions
├── cursor-rules.md                       # Cursor AI instructions
│
├── environments/
│   ├── dev/                              # Development environment (local apply allowed)
│   ├── uat/                              # UAT environment (CI/CD only)
│   └── prod/                             # Production (CI/CD + approval gate)
│
├── modules/
│   ├── aws/
│   │   └── networking/                   # AWS VPC, subnets
│   ├── azure/
│   │   └── networking/                   # Azure VNet, subnets
│   └── gcp/
│       └── networking/                   # GCP VPC, subnetworks
│
├── pipelines/
│   ├── github-actions/
│   │   └── terraform-ci-cd.yml           # GitHub Actions pipeline
│   └── azure-devops/
│       └── terraform-ci-cd.yml           # Azure DevOps pipeline
│
├── scripts/
│   ├── validate.sh                       # Local validation (fmt, validate, lint, scan)
│   ├── plan.sh                           # Terraform plan runner
│   └── apply.sh                          # Terraform apply runner (blocks prod outside CI)
│
├── architecture/
│   └── overview.md                       # Architecture and design decisions
│
└── docs/
    ├── onboarding.md                     # New project setup guide
    └── security-controls.md              # Security requirements and controls
```

---

## 🗂 Key Files

### `terraform-ai-skillset.md` — MOST IMPORTANT

The **single source of truth** for all Terraform rules. All AI tools and engineers MUST follow this file.

Covers: credentials · secrets · state · execution · environments · modules · naming · tagging · IAM · networking · security scanning

---

### `github-copilot-instructions.md`

Instructs GitHub Copilot to generate compliant Terraform code.

---

### `cursor-rules.md`

Instructs Cursor AI to follow enterprise Terraform standards.

---

## 🔐 Security Model

| Requirement | Implementation |
|---|---|
| No static credentials | OIDC / Workload Identity Federation |
| No secrets in state | `sensitive = true` + secret managers |
| No secrets in Git | `.gitignore` — never commit `.tfstate` or credentials |
| Least-privilege IAM | Per-service roles, no wildcard resource ARNs |
| Private networking | Default — no public endpoints without justification |
| Security scanning | `tflint` + `checkov`/`tfsec` in every pipeline |

---

## ⚙️ CI/CD Pipeline Flow

```
fmt → validate → tflint → checkov/tfsec → plan → approval gate → apply
```

- `plan` output is saved as artifact and used directly for `apply` — no re-plan on apply
- Production apply requires manual approval gate
- Destroy operations require separate explicit pipeline trigger

---

## 🌍 Multi-Cloud Authentication

| Cloud | Method |
|---|---|
| AWS | OIDC via GitHub Actions / Azure DevOps |
| Azure | Workload Identity Federation |
| GCP | Workload Identity Federation |

Static credentials are **never** used in any environment.

---

## 🚀 Quick Start

### Step 1 — Validate Locally

```bash
chmod +x scripts/*.sh
./scripts/validate.sh dev
```

### Step 2 — Plan

```bash
./scripts/plan.sh dev
```

### Step 3 — Push and Let Pipeline Handle Apply

Commit your changes. The CI/CD pipeline handles apply with appropriate approval gates.

---

## 🧩 Adding a New Module

1. Create directory: `modules/{cloud}/{module-name}/`
2. Create required files: `main.tf`, `variables.tf`, `outputs.tf`, `versions.tf`, `README.md`
3. Follow naming convention: `{project}-{environment}-{resource-type}-{identifier}`
4. Include mandatory tags/labels on all resources
5. Call the module from the relevant `environments/` directory

---

## 🤖 AI Integration

| Tool | Instruction File |
|---|---|
| GitHub Copilot | `github-copilot-instructions.md` |
| Cursor | `cursor-rules.md` |
| Claude / ChatGPT / CI generators | `terraform-ai-skillset.md` |

**All AI tools MUST follow `terraform-ai-skillset.md` as the primary rule source.**

---

## ✅ Compliance Checklist

Before merging any Terraform change:

- [ ] `terraform fmt` passes
- [ ] `terraform validate` passes
- [ ] `tflint` — no errors
- [ ] `checkov` — no HIGH or CRITICAL findings
- [ ] Remote backend configured
- [ ] State locking enabled
- [ ] No static credentials
- [ ] All resources tagged
- [ ] Modules called from `environments/` — no inline resources
- [ ] Naming convention followed
