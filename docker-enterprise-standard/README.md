# Docker Enterprise Standard

A production-grade, AI-ready Docker standard for building secure, scalable, and cloud-agnostic containerized applications.

This repository defines **how Docker must be written, structured, secured, and executed across all projects** in the organization.

**Designed for:**

| Audience | Usage |
|---|---|
| Developers | Start new projects from templates |
| Platform Engineers | Enforce standards org-wide |
| DevOps Engineers | Integrate into CI/CD pipelines |
| AI Coding Tools | Copilot, Cursor, Claude — follow `docker-ai-skillset.md` |

---

## 🎯 Purpose

This standard ensures every Docker-based project is:

- Secure by default
- Cloud and platform agnostic
- Consistent across teams
- Optimized for performance
- Ready for Kubernetes, ECS, Swarm, Azure App Service, and bare metal
- Fully AI-assisted (Copilot/Cursor friendly)

---

## 🧠 Core Principle

> A Docker image must run anywhere without modification.

If a Dockerfile depends on the environment, platform, or developer machine — **it is NOT compliant.**

---

## 📦 Repository Structure

```
docker-enterprise-standard/
│
├── docker-ai-skillset.md          # Single source of truth for all Docker rules
├── github-copilot-instructions.md # Copilot AI instructions
├── cursor-rules.md                # Cursor AI instructions
│
├── compose/                       # Environment-specific Compose files
├── dockerfiles/                   # Language-specific Dockerfiles
├── templates/                     # Ready-to-use project templates
├── hadolint/                      # Dockerfile linting config
├── trivy/                         # Security scanning config
└── ci-cd/                         # CI/CD pipeline examples
```

---

## 🗂 Key Files Explained

### 1. `docker-ai-skillset.md` — MOST IMPORTANT

The **single source of truth** for all Docker rules. All AI tools and engineers must follow this file.

Covers: security · build strategy · runtime config · logging · networking · platform compatibility

---

### 2. `github-copilot-instructions.md`

Instructs GitHub Copilot to generate compliant Dockerfiles.

Enforces:
- Non-root user (`ruladmin`)
- Multi-stage builds
- Runtime-only environment config
- No secrets in image layers
- Mandatory health checks

---

### 3. `cursor-rules.md`

Instructs Cursor AI to follow enterprise Docker standards when generating code.

---

### 4. `hadolint/`

Dockerfile linting configuration.

- Enforces Dockerfile best practices
- Detects insecure or inefficient patterns
- Blocks non-compliant builds in CI/CD

**Tool:** [Hadolint](https://github.com/hadolint/hadolint)

---

### 5. `trivy/`

Container image security scanning configuration.

- Detects CVE vulnerabilities
- Blocks deployments with HIGH/CRITICAL findings
- Scans image layers and dependencies

**Tool:** [Trivy](https://github.com/aquasecurity/trivy)

---

### 6. `templates/`

Ready-to-use project templates for:

| Language | Includes |
|---|---|
| Node.js | Dockerfile, `.dockerignore`, entrypoint, healthcheck |
| Python | Dockerfile, entrypoint |
| Go | Dockerfile, entrypoint |
| Java | Dockerfile, entrypoint |
| .NET | Dockerfile, entrypoint |
| PHP | Dockerfile, entrypoint |

> Developers **SHOULD** start from here for every new project.

---

### 7. `compose/`

Standard Docker Compose files per environment:

| File | Environment |
|---|---|
| `docker-compose.local-dev.yml` | Local development |
| `docker-compose.dev.yml` | Development |
| `docker-compose.stage.yml` | Staging |
| `docker-compose.preprod.yml` | Pre-production |
| `docker-compose.prod.yml` | Production |

Ensures consistent setup, zero config drift, and reproducible deployments.

---

### 8. `ci-cd/`

CI/CD pipeline integration examples for:
- GitHub Actions
- GitLab CI
- Jenkins
- Azure DevOps

Enforces Hadolint linting, Trivy scanning, and Docker build validation in every pipeline.

---

## 🚀 How to Use This in Your Project

### Step 1 — Clone Standard

```bash
git clone https://github.com/<org>/docker-enterprise-standard.git
```

### Step 2 — Copy Required Parts

```bash
cp -r docker-enterprise-standard/templates/nodejs my-app/
cp -r docker-enterprise-standard/compose my-app/
cp docker-enterprise-standard/docker-ai-skillset.md my-app/
```

### Step 3 — Add AI Instructions

Create `.github/copilot-instructions.md` in your repo with:

```
Follow docker-ai-skillset.md strictly for all Docker-related code.
```

### Step 4 — Build Docker Image

```bash
docker build -t my-app .
```

### Step 5 — Run Validation

```bash
# Lint Dockerfile
hadolint Dockerfile

# Security scan
trivy image my-app
```

---

## 🔐 Security Rules Summary

All Docker images MUST:

- Run as non-root user (`ruladmin`)
- Never include secrets in the build or image layers
- Use runtime environment variables only
- Pass vulnerability scan (no HIGH or CRITICAL CVEs)
- Expose logs via `stdout`/`stderr` only

---

## ⚙️ Performance Rules

- Use multi-stage builds
- Minimize final image size
- Use BuildKit cache optimization
- Remove build dependencies in the final stage
- Use lightweight base images (`alpine` / `distroless`)

---

## 🌍 Platform Compatibility

Every Docker image MUST run unchanged on:

- Docker Engine
- Docker Compose
- Kubernetes
- Docker Swarm
- AWS ECS / Fargate
- Azure App Service / Container Apps
- Google Cloud Run
- Bare metal servers

---

## 🤖 AI Integration

This repository is optimized for AI coding tools:

| Tool | Instruction File |
|---|---|
| GitHub Copilot | `github-copilot-instructions.md` |
| Cursor | `cursor-rules.md` |
| Claude / ChatGPT / CI generators | `docker-ai-skillset.md` |

**All AI tools MUST follow `docker-ai-skillset.md` as the primary rule source.**

---

## ✅ Outcome of Using This Standard

After adoption, teams get:

- 80% fewer Docker-related issues in production
- Consistent deployments across all environments
- Secure-by-default containers
- AI-generated Dockerfiles that are production-ready
- Reduced onboarding time for new developers
- Unified DevOps practices across all teams

