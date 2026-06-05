# Docker Copilot Rules

Always follow `docker-ai-skillset.md` as the primary source.

## Key Rules When Generating Dockerfiles

### Security
- MUST use non-root user: `ruladmin` (UID 1000)
- MUST NOT hardcode secrets, API keys, or passwords
- MUST use multi-stage builds
- MUST minimize attack surface

### Configuration
- Configuration MUST come from runtime environment variables
- MUST support these platforms without modification:
  - Docker Compose (env from .env file)
  - Kubernetes (env from secrets)
  - AWS ECS (env from Secrets Manager)
  - Azure App Service (env from Key Vault)
  - Docker Swarm (env from secrets)
- MUST validate required environment variables in entrypoint

### Health & Monitoring
- MUST include HEALTHCHECK instruction
- MUST expose `/health` endpoint or equivalent
- Logs MUST go to stdout/stderr only (no files)

### Port Mapping
- Docker Compose MUST use `127.0.0.1:port:port` (localhost only)
- NEVER expose to `0.0.0.0` unless explicitly needed for public service

### Templates & Examples
- Reference templates in `templates/` folder
- Reference compose files in `compose/` folder
- Follow entrypoint pattern from `templates/*/docker/entrypoint.sh`

## Generation Patterns

When asked to create a Dockerfile:

1. **Use multi-stage build** - separate builder and runtime stages
2. **Non-root user** - add `ruladmin` user in runtime stage
3. **No secrets in ENV** - omit hardcoded values
4. **Health check** - always include HEALTHCHECK
5. **Entrypoint script** - include validation logic
6. **Optimized base image** - prefer distroless > alpine > slim

## Docker Compose Pattern

```yaml
services:
  app:
    environment:
      - DATABASE_URL=${DATABASE_URL}
      - LOG_LEVEL=${LOG_LEVEL}
    ports:
      - "127.0.0.1:8080:8080"  # Localhost only!
```

Never:
```yaml
ports:
  - "8080:8080"          # Wrong - exposes to 0.0.0.0
  - "0.0.0.0:8080:8080"  # Wrong - explicitly exposed
```

## Reference Files

- `docker-ai-skillset.md` - Complete rules (primary)
- `templates/` - Working examples
- `compose/` - Environment-specific files
