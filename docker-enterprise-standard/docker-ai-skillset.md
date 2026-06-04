# Docker AI Skillset Standard (Enterprise v1.0)

This document is the SINGLE source of truth for all Docker-related AI-generated code.

All AI tools (GitHub Copilot, Cursor, Claude, ChatGPT, CI generators) MUST follow these rules strictly.

If any instruction conflicts with convenience, performance, or readability:
→ SECURITY > PORTABILITY > PERFORMANCE > CONVENIENCE

---

# 1. CORE PRINCIPLES

Every Docker implementation MUST follow:

- Security-first design
- Cloud & platform agnostic execution
- Runtime-only configuration
- Minimal image size
- Fast build performance
- Reproducible builds
- Observability by default

---

# 2. USER & SECURITY MODEL (MANDATORY)

- Container MUST NEVER run as root
- MUST use this user only: ruladmin

- No other user is allowed unless explicitly approved

- No sudo usage inside container

---

# 3. SECRETS RULES (CRITICAL)

- NEVER store secrets in:
- Dockerfile
- Image layers
- Build args (ARG)
- ENV at build time

- ONLY allowed at runtime:
- environment variables
- secret managers (K8s, AWS, Azure, Vault)

---

# 4. BUILD STRATEGY

- MUST use multi-stage builds for all production images
- MUST separate:
- build stage
- runtime stage

- MUST minimize final image size

- Preferred base images:
1. distroless (best security)
2. alpine (lightweight)
3. debian-slim (compatibility fallback)

---

# 5. LAYER OPTIMIZATION

- Combine RUN commands when possible
- Avoid unnecessary layers
- Use cache-friendly ordering:

1. dependency install first
2. source copy later

Example order:
COPY package*.json ./
RUN install dependencies
COPY . .


---

# 6. RUNTIME CONFIGURATION (STRICT)

- All configuration MUST come from runtime environment variables
- Build-time configuration is NOT allowed

FORBIDDEN:
- ARG for runtime logic
- hardcoded config values in image

---

# 7. LOGGING STANDARD

- ALL logs MUST go to:
  - stdout
  - stderr

FORBIDDEN:
- file-based logging inside container

Reason:
→ Platform must handle logs (K8s, ECS, Docker, Azure, etc.)

---

# 8. ENTRYPOINT RULES

- Every container MUST have a clear entrypoint
- Entrypoint MUST:
  - validate env vars
  - run migrations if needed
  - start application

- Must support environment-based behavior:
  - local-dev
  - dev
  - stage
  - preprod
  - prod

---

# 9. HEALTH CHECK (MANDATORY)

- Every production container MUST include HEALTHCHECK

- Must expose:
  - /health OR equivalent endpoint

Example requirement:
- readiness check
- liveness check (platform handled if Kubernetes)

---

# 10. NETWORKING RULES

- Each project MUST use isolated Docker network
- No reliance on default bridge network
- Service discovery MUST use service names, not IPs

---

# 11. PORTABILITY REQUIREMENT

A single Docker image MUST run unchanged on:

- Docker Engine
- Docker Compose
- Docker Swarm
- Kubernetes
- AWS ECS / Fargate
- Azure App Service / Container Apps
- Bare metal Docker

NO platform-specific logic allowed in Dockerfile.

---

# 12. DOCKER COMPOSE COMPATIBILITY

Every project MUST support:

- docker-compose.local-dev.yml
- docker-compose.dev.yml
- docker-compose.stage.yml
- docker-compose.preprod.yml
- docker-compose.prod.yml

Each environment MUST NOT change Dockerfile behavior.

Only runtime configuration changes are allowed.

---

# 13. PERFORMANCE RULES

- Enable BuildKit
- Use cache mounts where possible
- Avoid unnecessary package installs
- Remove build dependencies in final stage

---

# 14. IMAGE SECURITY RULES

- Must pass vulnerability scanning (Trivy / Grype)
- No HIGH or CRITICAL vulnerabilities allowed
- Must include minimal attack surface

---

# 15. OBSERVABILITY REQUIREMENTS

Containers MUST support:

- stdout logging
- health check endpoint
- structured logs (preferred JSON)

---

# 16. ENFORCEMENT LOGIC (IMPORTANT)

AI MUST FOLLOW THESE RULES:

- Do NOT assume shortcuts
- Do NOT ignore security rules
- Do NOT introduce host dependency
- Do NOT bake environment-specific logic into image

If unsure:
→ choose safest option
→ prefer portability over optimization

---

# 17. GOLDEN RULE

A Docker image is ONLY valid if it is:

- Secure
- Portable
- Stateless
- Runtime configurable
- Production deployable without modification
