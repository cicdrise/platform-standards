# Docker Copilot Rules

Always follow docker-ai-skillset.md.

When generating Dockerfiles:

- MUST use multi-stage builds
- MUST run as user: ruladmin
- MUST NOT hardcode secrets
- MUST use runtime env vars only
- MUST expose logs via stdout/stderr
- MUST include HEALTHCHECK
- MUST support docker-compose, swarm, kubernetes, ecs, azure app service
- MUST optimize image size and build cache