# Multi-stage Node.js Dockerfile
# Follows docker-enterprise-standard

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

# Runtime environment variables (no secrets)
ENV NODE_ENV=${NODE_ENV:-development} \
    PORT=${PORT:-8080}

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=40s --retries=3 \
    CMD node -e "require('http').get('http://localhost:${PORT:-8080}/health', (r) => {if (r.statusCode !== 200) throw new Error(r.statusCode)})"

# Switch user
USER ruladmin

EXPOSE ${PORT}

COPY docker/entrypoint.sh /
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
CMD ["node", "dist/index.js"]
