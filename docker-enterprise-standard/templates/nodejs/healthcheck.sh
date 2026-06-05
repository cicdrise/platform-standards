#!/bin/bash
# Node.js Health Check Script
# Used by HEALTHCHECK in Dockerfile
# Follows docker-enterprise-standard

PORT=${PORT:-8080}
TIMEOUT=${HEALTH_CHECK_TIMEOUT:-3}
RETRIES=${HEALTH_CHECK_RETRIES:-3}
ENDPOINT=${HEALTH_ENDPOINT:-/health}

# Attempt health check with retries
for i in $(seq 1 $RETRIES); do
    if curl -f -s --max-time $TIMEOUT http://localhost:$PORT$ENDPOINT >/dev/null 2>&1; then
        exit 0
    fi
    
    if [ $i -lt $RETRIES ]; then
        sleep 1
    fi
done

exit 1
