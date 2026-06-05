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

**NEVER store secrets in:**
- Dockerfile
- Image layers
- Build args (ARG)
- ENV instructions at build time

**ONLY allowed at runtime via:**
- Environment variables (passed at container start)
- Secret managers:
  - **Kubernetes:** Secret volumes or mounted env vars
  - **AWS ECS/Fargate:** Secrets Manager or Parameter Store
  - **Azure App Service:** Key Vault references
  - **Docker Compose:** .env file or environment section
  - **Docker Swarm:** Secrets objects
  - **Bare Metal:** Environment variables from host

**Example - WRONG (Build-time):**
```dockerfile
ENV DATABASE_URL=postgres://user:pass@db:5432/mydb  # BAD!
ENV API_KEY=secret123                                # BAD!
```

**Example - CORRECT (Runtime):**
```dockerfile
# No ENV for secrets - they come at runtime
# Entrypoint or application loads from environment
```

Then deploy with:
```bash
# Docker run
docker run -e DATABASE_URL="postgres://..." app

# Docker Compose
services:
  app:
    environment:
      - DATABASE_URL=${DATABASE_URL}  # From .env file
      - API_KEY=${API_KEY}            # From .env file

# Kubernetes
env:
  - name: DATABASE_URL
    valueFrom:
      secretKeyRef:
        name: app-secrets
        key: database-url

# ECS Task Definition
"environment": [
  { "name": "DATABASE_URL", "value": "arn:aws:secretsmanager:..." }
]
```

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

Every container MUST have a clear entrypoint that:

1. **Validates required environment variables** at startup
2. **Runs migrations/initialization** if needed
3. **Starts the application** with proper error handling
4. **Supports multiple environments** via runtime configuration
5. **Provides clear error messages** if configuration is missing

**Required Entrypoint Pattern:**

```bash
#!/bin/bash
set -e  # Exit on any error

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Validate required environment variables
validate_env() {
    local required_vars=("ENVIRONMENT" "LOG_LEVEL")
    local missing_vars=()
    
    for var in "${required_vars[@]}"; do
        if [ -z "${!var}" ]; then
            missing_vars+=("$var")
        fi
    done
    
    if [ ${#missing_vars[@]} -gt 0 ]; then
        echo -e "${RED}ERROR: Missing required environment variables:${NC}"
        printf '%s\n' "${missing_vars[@]}" | sed 's/^/  - /'
        echo ""
        echo "Example:"
        echo "  export ENVIRONMENT=dev"
        echo "  export LOG_LEVEL=info"
        exit 1
    fi
}

# Set default values for optional variables
set_defaults() {
    export ENVIRONMENT=${ENVIRONMENT:-dev}
    export LOG_LEVEL=${LOG_LEVEL:-info}
    export PORT=${PORT:-8080}
}

# Run database migrations (if needed)
run_migrations() {
    if [ "$RUN_MIGRATIONS" = "true" ]; then
        echo -e "${YELLOW}Running database migrations...${NC}"
        # Command specific to your app
        python manage.py migrate || exit 1
        echo -e "${GREEN}✓ Migrations completed${NC}"
    fi
}

# Startup sequence
main() {
    echo -e "${GREEN}Starting application...${NC}"
    echo "Environment: $ENVIRONMENT"
    echo "Log Level: $LOG_LEVEL"
    
    validate_env
    set_defaults
    run_migrations
    
    echo -e "${GREEN}✓ Entrypoint validation passed${NC}"
    
    # Start the application
    exec "$@"
}

# Run main function
main "$@"
```

**Usage in Dockerfile:**
```dockerfile
COPY docker/entrypoint.sh /
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
CMD ["python", "app.py"]
```

**Deployment Examples:**

Docker CLI:
```bash
docker run -e ENVIRONMENT=prod -e LOG_LEVEL=info myapp:latest
```

Docker Compose:
```yaml
services:
  app:
    entrypoint: /entrypoint.sh
    command: ["python", "app.py"]
    environment:
      - ENVIRONMENT=dev
      - LOG_LEVEL=debug
```

Kubernetes:
```yaml
spec:
  containers:
  - name: app
    image: myapp:latest
    command: ["/entrypoint.sh"]
    args: ["python", "app.py"]
    env:
    - name: ENVIRONMENT
      value: "prod"
```

---

# 9. HEALTH CHECK (MANDATORY)

Every production container MUST include HEALTHCHECK instruction.

Must expose:
- `/health` OR equivalent endpoint (readiness check)
- Application must be responsive before considered healthy

**Health Check Patterns by Language:**

**Node.js / Express:**
```javascript
// health-check.js
app.get('/health', (req, res) => {
  res.status(200).json({
    status: 'healthy',
    timestamp: new Date().toISOString()
  });
});
```

**Python / FastAPI:**
```python
@app.get("/health")
async def health_check():
    return {
        "status": "healthy",
        "timestamp": datetime.now().isoformat()
    }
```

**Go / Gin:**
```go
router.GET("/health", func(c *gin.Context) {
    c.JSON(200, gin.H{
        "status": "healthy",
        "timestamp": time.Now().Format(time.RFC3339),
    })
})
```

**Health Check Script (for non-HTTP apps):**
```bash
#!/bin/bash
# healthcheck.sh

PORT=${PORT:-8080}
TIMEOUT=${HEALTH_CHECK_TIMEOUT:-3}
RETRIES=${HEALTH_CHECK_RETRIES:-3}

for i in $(seq 1 $RETRIES); do
    if curl -f -s --max-time $TIMEOUT http://localhost:$PORT/health >/dev/null 2>&1; then
        exit 0
    fi
    if [ $i -lt $RETRIES ]; then
        sleep 1
    fi
done

exit 1
```

**Dockerfile Health Check Instruction:**
```dockerfile
# For HTTP endpoints
HEALTHCHECK --interval=30s --timeout=3s --start-period=40s --retries=3 \
    CMD curl -f -s http://localhost:${PORT:-8080}/health || exit 1

# OR for script-based checks
COPY docker/healthcheck.sh /
RUN chmod +x /healthcheck.sh
HEALTHCHECK --interval=30s --timeout=3s --start-period=40s --retries=3 \
    CMD /healthcheck.sh
```

**Platform-Specific Health Checks:**

Kubernetes (ignores Dockerfile HEALTHCHECK):
```yaml
livenessProbe:
  httpGet:
    path: /health
    port: 8080
  initialDelaySeconds: 40
  periodSeconds: 30
  timeoutSeconds: 3
  failureThreshold: 3

readinessProbe:
  httpGet:
    path: /health
    port: 8080
  initialDelaySeconds: 10
  periodSeconds: 10
  timeoutSeconds: 2
  failureThreshold: 2
```

ECS (uses Dockerfile HEALTHCHECK):
```json
{
  "healthCheck": {
    "command": ["CMD-SHELL", "curl -f http://localhost:8080/health || exit 1"],
    "interval": 30,
    "timeout": 3,
    "retries": 3,
    "startPeriod": 40
  }
}
```

---

# 10. NETWORKING RULES

- Each project MUST use isolated Docker network
- No reliance on default bridge network
- Service discovery MUST use service names, not IPs

**Port Mapping Rules (CRITICAL for docker-compose):**

For local development and single-host deployments, port mappings MUST:
1. Bind to **localhost by default** (not 0.0.0.0)
2. Use format: `127.0.0.1:hostport:containerport`
3. Never expose to outside network unless explicitly needed

**Example - CORRECT (docker-compose):**
```yaml
services:
  app:
    ports:
      - "127.0.0.1:8080:8080"      # localhost only
      - "127.0.0.1:3000:3000"      # localhost only

  database:
    ports:
      - "127.0.0.1:5432:5432"      # localhost only
```

**Example - WRONG (exposed to all interfaces):**
```yaml
services:
  app:
    ports:
      - "8080:8080"                 # BAD! Opens to 0.0.0.0
      - "0.0.0.0:3000:3000"         # BAD! Explicitly exposed
```

**Exception - When to expose publicly:**
Only for actual public-facing services (API gateways, web servers):
```yaml
services:
  ingress:
    ports:
      - "80:8080"        # OK for public web server
      - "443:8443"       # OK for HTTPS
```

**Platform-Specific Behavior:**
- **Local Docker/Docker Compose:** Use `127.0.0.1:port:port`
- **Docker Swarm/Kubernetes:** Ignore port mappings, use Service/Ingress abstractions
- **ECS/App Service:** Ignore port mappings, use load balancer rules
- **Container will always listen on 0.0.0.0 internally** - networking layer controls access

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

# 12. DOCKER COMPOSE & SWARM COMPATIBILITY

Every project MUST support:

- docker-compose.local-dev.yml
- docker-compose.dev.yml
- docker-compose.stage.yml
- docker-compose.preprod.yml
- docker-compose.prod.yml
- docker-stack.local-dev.yml
- docker-stack.dev.yml
- docker-stack.stage.yml
- docker-stack.preprod.yml
- docker-stack.prod.yml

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

# 16. ENVIRONMENT CONFIGURATION BY PLATFORM

Every container image MUST support runtime environment configuration across all deployment platforms:

## Docker Compose (Local Dev / Single Host)
```yaml
# .env file
DATABASE_URL=postgres://user:pass@localhost:5432/mydb
API_KEY=dev-key-12345
LOG_LEVEL=debug

# docker-compose.yml
services:
  app:
    image: myapp:latest
    environment:
      - DATABASE_URL=${DATABASE_URL}
      - API_KEY=${API_KEY}
      - LOG_LEVEL=${LOG_LEVEL}
    ports:
      - "127.0.0.1:8080:8080"
```

## Kubernetes
```yaml
# secrets.yaml
apiVersion: v1
kind: Secret
metadata:
  name: app-secrets
type: Opaque
stringData:
  database-url: postgres://user:pass@postgres:5432/mydb
  api-key: k8s-secret-key

# deployment.yaml
spec:
  containers:
  - name: app
    image: myapp:latest
    env:
    - name: DATABASE_URL
      valueFrom:
        secretKeyRef:
          name: app-secrets
          key: database-url
    - name: API_KEY
      valueFrom:
        secretKeyRef:
          name: app-secrets
          key: api-key
    - name: LOG_LEVEL
      value: "info"
```

## AWS ECS / Fargate
```json
{
  "containerDefinitions": [{
    "name": "app",
    "image": "myapp:latest",
    "environment": [
      { "name": "LOG_LEVEL", "value": "info" }
    ],
    "secrets": [
      {
        "name": "DATABASE_URL",
        "valueFrom": "arn:aws:secretsmanager:region:account:secret:app/db-url"
      },
      {
        "name": "API_KEY",
        "valueFrom": "arn:aws:secretsmanager:region:account:secret:app/api-key"
      }
    ]
  }]
}
```

## Azure App Service / Container Apps
```json
{
  "properties": {
    "containers": [
      {
        "name": "app",
        "image": "myapp:latest",
        "env": [
          { "name": "DATABASE_URL", "value": "@Microsoft.KeyVault(SecretUri=https://myvault.vault.azure.net/secrets/db-url/)" },
          { "name": "API_KEY", "value": "@Microsoft.KeyVault(SecretUri=https://myvault.vault.azure.net/secrets/api-key/)" },
          { "name": "LOG_LEVEL", "value": "info" }
        ]
      }
    ]
  }
}
```

## Docker Swarm
```yaml
version: '3.8'
services:
  app:
    image: myapp:latest
    env_file:
      - .env
    environment:
      - LOG_LEVEL=${LOG_LEVEL}
    secrets:
      - db_password
    ports:
      - target: 8080
        published: 8080
        protocol: tcp
        mode: ingress
    deploy:
      replicas: 1
      resources:
        limits:
          cpus: '0.30'
          memory: 200M
        reservations:
          cpus: '0.05'
          memory: 128M
      update_config:
        parallelism: 1
        delay: 10s
        order: start-first
        failure_action: rollback
      restart_policy:
        condition: on-failure
        delay: 5s
        max_attempts: 5
    networks:
      - app-overlay

secrets:
  db_password:
    external: true

networks:
  app-overlay:
    driver: overlay
```

**Stack file naming must follow compose conventions:** `docker-stack.<environment>.yml`.

---

# 17. DOCKERFILE TEMPLATES BY LANGUAGE

## Node.js / Express

```dockerfile
# Multi-stage build
FROM node:20-alpine AS builder

WORKDIR /build

# Install dependencies
COPY package*.json ./
RUN npm ci --only=production && \
    npm cache clean --force

# Build stage (if needed)
COPY . .
RUN npm run build 2>/dev/null || true

# Runtime stage
FROM node:20-alpine

WORKDIR /app

# Create non-root user
RUN addgroup -g 1000 ruladmin && \
    adduser -D -u 1000 -G ruladmin ruladmin

# Copy from builder
COPY --from=builder /build/node_modules ./node_modules
COPY --from=builder /build/package*.json ./
COPY --from=builder /build/dist ./dist 2>/dev/null || \
    COPY --from=builder /build/src ./src

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=40s --retries=3 \
    CMD node -e "require('http').get('http://localhost:${PORT:-8080}/health', (r) => {if (r.statusCode !== 200) throw new Error(r.statusCode)})"

# Switch user
USER ruladmin

EXPOSE ${PORT:-8080}

ENTRYPOINT ["node"]
CMD ["dist/index.js"]
```

## Python / FastAPI

```dockerfile
FROM python:3.11-slim AS builder

WORKDIR /build

# Install build dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt .
RUN pip install --no-cache-dir --user -r requirements.txt

# Runtime stage
FROM python:3.11-slim

WORKDIR /app

# Install only runtime dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Create non-root user
RUN useradd -m -u 1000 ruladmin

# Copy Python dependencies
COPY --from=builder /root/.local /home/ruladmin/.local

# Copy application
COPY --chown=ruladmin:ruladmin . .

# Environment variables
ENV PATH=/home/ruladmin/.local/bin:$PATH \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PORT=8080

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=40s --retries=3 \
    CMD curl -f http://localhost:${PORT}/health || exit 1

USER ruladmin

EXPOSE ${PORT}

COPY docker/entrypoint.sh /
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "${PORT}"]
```

## Go / Golang

```dockerfile
FROM golang:1.21-alpine AS builder

WORKDIR /build

# Copy go mod files
COPY go.mod go.sum ./
RUN go mod download

# Build app
COPY . .
RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 \
    go build -ldflags="-s -w" -o /build/app .

# Runtime stage - distroless for maximum security
FROM gcr.io/distroless/base-debian12

WORKDIR /app

# Copy binary from builder
COPY --from=builder /build/app /app

# Non-root user already in distroless
USER nonroot

EXPOSE 8080

ENTRYPOINT ["/app"]
```

## PHP

```dockerfile
FROM php:8.2-fpm-alpine AS builder

WORKDIR /build

# Install PHP extensions
RUN apk add --no-cache --virtual .build-deps \
    $PHPIZE_DEPS \
    && docker-php-ext-install pdo pdo_mysql \
    && apk del .build-deps

# Copy composer files
COPY composer.* ./
RUN curl -sS https://getcomposer.org/installer | php && \
    php composer.phar install --no-dev --optimize-autoloader

# Runtime stage
FROM php:8.2-fpm-alpine

WORKDIR /app

# Install runtime dependencies
RUN apk add --no-cache \
    curl \
    mysql-client

# Create non-root user
RUN addgroup -g 1000 ruladmin && \
    adduser -D -u 1000 -G ruladmin ruladmin

# Copy from builder
COPY --from=builder /build/vendor ./vendor
COPY --from=builder /build/composer.lock ./
COPY --chown=ruladmin:ruladmin . .

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=40s --retries=3 \
    CMD curl -f http://localhost:9000/health || exit 1

USER ruladmin

EXPOSE 9000

COPY docker/entrypoint.sh /
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
CMD ["php-fpm"]
```

---

# 18. DOCKER COMPOSE TEMPLATES

## Local Development (docker-compose.local-dev.yml)

```yaml
version: '3.8'

services:
  app:
    build:
      context: .
      dockerfile: Dockerfile
    container_name: myapp-dev
    environment:
      ENVIRONMENT: local-dev
      LOG_LEVEL: debug
      DATABASE_URL: postgres://postgres:postgres@db:5432/myapp_dev
      REDIS_URL: redis://cache:6379/0
    ports:
      - "127.0.0.1:8080:8080"
    volumes:
      - .:/app
      - /app/node_modules
    depends_on:
      db:
        condition: service_healthy
      cache:
        condition: service_healthy
    networks:
      - local-dev

  db:
    image: postgres:15-alpine
    container_name: myapp-db-dev
    environment:
      POSTGRES_USER: postgres
      POSTGRES_PASSWORD: postgres
      POSTGRES_DB: myapp_dev
    ports:
      - "127.0.0.1:5432:5432"
    volumes:
      - postgres_data:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U postgres"]
      interval: 10s
      timeout: 5s
      retries: 3
    networks:
      - local-dev

  cache:
    image: redis:7-alpine
    container_name: myapp-cache-dev
    ports:
      - "127.0.0.1:6379:6379"
    healthcheck:
      test: ["CMD", "redis-cli", "ping"]
      interval: 10s
      timeout: 5s
      retries: 3
    networks:
      - local-dev

volumes:
  postgres_data:

networks:
  local-dev:
    driver: bridge
```

## Production (docker-compose.prod.yml)

```yaml
version: '3.8'

services:
  app:
    image: myapp:latest
    restart: always
    environment:
      ENVIRONMENT: prod
      LOG_LEVEL: info
      DATABASE_URL: ${DATABASE_URL}
      REDIS_URL: ${REDIS_URL}
      API_KEY: ${API_KEY}
    ports:
      - "127.0.0.1:8080:8080"
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:8080/health"]
      interval: 30s
      timeout: 3s
      retries: 3
      start_period: 40s
    networks:
      - prod
    depends_on:
      - db
      - cache

  db:
    image: postgres:15-alpine
    restart: always
    environment:
      POSTGRES_USER: ${DB_USER}
      POSTGRES_PASSWORD: ${DB_PASSWORD}
      POSTGRES_DB: ${DB_NAME}
    volumes:
      - postgres_data:/var/lib/postgresql/data
    ports:
      - "127.0.0.1:5432:5432"
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U ${DB_USER}"]
      interval: 30s
      timeout: 5s
      retries: 3
    networks:
      - prod

  cache:
    image: redis:7-alpine
    restart: always
    ports:
      - "127.0.0.1:6379:6379"
    healthcheck:
      test: ["CMD", "redis-cli", "ping"]
      interval: 30s
      timeout: 5s
      retries: 3
    networks:
      - prod

volumes:
  postgres_data:

networks:
  prod:
    driver: bridge
```

## .env Example File

```bash
# Environment Configuration
ENVIRONMENT=dev
LOG_LEVEL=info
PORT=8080

# Database
DATABASE_URL=postgres://postgres:postgres@db:5432/myapp_dev
DB_USER=postgres
DB_PASSWORD=postgres
DB_NAME=myapp_dev

# Cache
REDIS_URL=redis://cache:6379/0

# Application Secrets (for docker-compose only)
API_KEY=dev-api-key-12345
JWT_SECRET=dev-jwt-secret-12345

# Optional
RUN_MIGRATIONS=true
DEBUG=false
```

---

# 19. COMMON ISSUES & FIXES

## Issue: "Secrets in Docker Image"

**Wrong:**
```dockerfile
ENV API_KEY=secret123
RUN export API_KEY=secret123
ARG API_KEY=secret123
```

**Correct:**
```dockerfile
# No secrets in Dockerfile
# Pass at runtime:
docker run -e API_KEY=secret123 myapp
```

## Issue: "Exposed to 0.0.0.0 instead of localhost"

**Wrong (docker-compose):**
```yaml
ports:
  - "8080:8080"          # Opens to all interfaces
  - "0.0.0.0:8080:8080"  # Explicitly wrong
```

**Correct:**
```yaml
ports:
  - "127.0.0.1:8080:8080"  # Localhost only
```

## Issue: "Environment Variables Missing at Runtime"

**Wrong (App fails to start):**
```bash
# No validation in entrypoint
docker run myapp  # Crashes because DATABASE_URL not set
```

**Correct:**
```bash
# Entrypoint validates required vars
docker run -e DATABASE_URL=postgres://... myapp  # Works
```

---

# 20. ENFORCEMENT LOGIC (IMPORTANT)

AI MUST FOLLOW THESE RULES:

- Do NOT assume shortcuts
- Do NOT ignore security rules
- Do NOT introduce host dependency
- Do NOT bake environment-specific logic into image

If unsure:
→ choose safest option
→ prefer portability over optimization

---

# 21. GOLDEN RULE

A Docker image is ONLY valid if it is:

- Secure
- Portable
- Stateless
- Runtime configurable
- Production deployable without modification
