# Multi-stage Go Dockerfile
# Uses distroless for maximum security
# Follows docker-enterprise-standard

FROM golang:1.21-alpine AS builder

WORKDIR /build

# Copy go mod files
COPY go.mod go.sum ./

# Download dependencies
RUN go mod download

# Copy source code
COPY . .

# Build application (disable CGO for distroless compatibility)
RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 \
    go build \
    -ldflags="-s -w -X main.Version=$(git describe --tags --always 2>/dev/null || echo 'dev')" \
    -o /build/app .

# Runtime stage - distroless for maximum security
# NonRoot user already built into distroless
FROM gcr.io/distroless/base-debian12

WORKDIR /app

# Copy binary from builder
COPY --from=builder /build/app /app

# Runtime environment variables (distroless doesn't need these, but container may set them)
# Port is typically 8080 for Go apps
ENV PORT=8080

# Health check (using distroless - must use binary paths)
HEALTHCHECK --interval=30s --timeout=3s --start-period=40s --retries=3 \
    CMD ["/bin/sh", "-c", "wget --no-verbose --tries=1 --spider http://localhost:8080/health || exit 1"]

# Run as nonroot user (built into distroless, UID 65532)
USER nonroot

EXPOSE 8080

# Distroless has no shell, start binary directly
ENTRYPOINT ["/app"]
