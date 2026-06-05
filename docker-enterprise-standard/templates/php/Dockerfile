# Multi-stage PHP Dockerfile
# Follows docker-enterprise-standard

FROM php:8.2-fpm-alpine AS builder

WORKDIR /build

# Install Composer and dependencies
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

COPY composer.* ./
RUN composer install --no-dev --optimize-autoloader --no-progress

# Runtime stage
FROM php:8.2-fpm-alpine

WORKDIR /app

# Install runtime dependencies and required extensions
RUN apk add --no-cache --virtual .build-deps \
    $PHPIZE_DEPS \
    && apk add --no-cache \
    curl \
    mysql-client \
    postgresql-client \
    && docker-php-ext-install pdo pdo_mysql bcmath \
    && apk del .build-deps

# Create non-root user
RUN addgroup -g 1000 ruladmin && \
    adduser -D -u 1000 -G ruladmin ruladmin

# Copy from builder
COPY --from=builder /build/vendor ./vendor
COPY --from=builder /build/composer.lock ./
COPY --chown=ruladmin:ruladmin . .

# Runtime environment variables (no secrets)
ENV ENVIRONMENT=${ENVIRONMENT:-development} \
    LOG_LEVEL=${LOG_LEVEL:-info}

# Health check for PHP-FPM process
HEALTHCHECK --interval=30s --timeout=3s --start-period=40s --retries=3 \
    CMD pgrep php-fpm >/dev/null 2>&1 || exit 1

# Switch to non-root user
USER ruladmin

EXPOSE 9000

# Copy entrypoint script
COPY --chown=ruladmin:ruladmin docker/entrypoint.sh /
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
CMD ["php-fpm"]
