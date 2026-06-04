# Pipeline AI Skillset Standard (Enterprise Multi-Platform)

This document defines how all CI/CD pipelines MUST behave across all deployment platforms.

Applies to:
- Jenkins
- GitHub Actions
- GitLab CI
- Azure Pipelines
- AWS CodePipeline

---

# 🧠 CORE PRINCIPLE

A pipeline MUST be:

- platform agnostic
- environment driven
- secret-safe
- reproducible
- deployment-runtime aware

---

# 🚀 SUPPORTED DEPLOYMENT RUNTIMES

All pipelines MUST support:

## 1. Docker Swarm
- stack deploy only
- no manual container management

## 2. Docker Compose
- docker compose up/down only
- no manual container orchestration

## 3. AWS ECS
- task definition based deployment
- image-based deployment only

## 4. Azure App Service
- container registry based deployment
- no local builds in production

## 5. Bare Metal
- local docker engine only
- env file based configuration only

---

# 🔐 ENVIRONMENT HANDLING RULES

Pipelines MUST support:

## Secret Sources:

- AWS Secrets Manager
- Azure Key Vault
- Jenkins credential store
- Local .env files (dev only)

---

## RULES:

- NEVER hardcode secrets in pipeline
- NEVER commit .env files
- NEVER expose secrets in logs
- ALWAYS inject at runtime

---

# ⚙️ EXECUTION FLOW STANDARD

Every pipeline MUST follow:
checkout → build → tag → scan → deploy → verify → cleanup


---

# 🐳 DOCKER RULES

- always build image before deploy
- always tag with build number + latest
- never deploy untagged images
- cleanup old images after deployment

---

# 🌍 ENVIRONMENT RULES

Supported environments:

- dev
- uat
- stage
- preprod
- prod

RULES:
- prod requires approval
- dev can auto deploy
- uat/stage require validation

---

# 🔐 SECURITY RULES

- no static credentials
- use secret manager integration
- use IAM roles / OIDC where possible
- encrypt all environment files
- mask secrets in logs

---

# 🧠 PLATFORM ABSTRACTION RULE

Pipelines MUST NOT be tightly coupled to:

- Swarm
- ECS
- App Service
- Compose

Instead:

→ use runtime abstraction layer

Example:
deploy(type="app-service")
deploy(type="ecs")
deploy(type="swarm")
deploy(type="compose")

---

# 📦 ARTIFACT RULES

- only Docker images are deployable artifacts
- no raw binaries in production
- no build artifacts stored in Jenkins workspace

---

# 🔍 VERIFICATION RULES

After deployment:

- check running service status
- validate health endpoint
- verify logs stream stdout
- confirm rollback ability

---

# 🧹 CLEANUP RULES

- remove unused images
- remove dangling containers
- keep last 2 versions only

---

# 🚀 GOLDEN RULE

A pipeline is INVALID if:

- it stores secrets
- it is platform specific
- it cannot run in CI/CD
- it cannot be reproduced