#!/bin/bash
# Node.js Application Entrypoint
# Validates environment variables and starts the application
# Follows docker-enterprise-standard

set -e  # Exit on any error

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# ============================================================================
# CONFIGURATION
# ============================================================================

# Required environment variables (add your app-specific ones)
REQUIRED_ENV_VARS=(
    "ENVIRONMENT"
    "LOG_LEVEL"
)

# Optional environment variables with defaults
OPTIONAL_ENV_VARS=(
    "ENVIRONMENT:development"
    "LOG_LEVEL:info"
    "PORT:8080"
    "NODE_ENV:development"
)

# ============================================================================
# FUNCTIONS
# ============================================================================

# Print colored output
print_header() {
    echo -e "${BLUE}▶ $1${NC}"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

# Validate required environment variables
validate_env() {
    print_header "Validating environment variables..."
    
    local missing_vars=()
    
    for var in "${REQUIRED_ENV_VARS[@]}"; do
        if [ -z "${!var}" ]; then
            missing_vars+=("$var")
        fi
    done
    
    if [ ${#missing_vars[@]} -gt 0 ]; then
        print_error "Missing required environment variables:"
        printf '%s\n' "${missing_vars[@]}" | sed 's/^/  - /'
        echo ""
        echo "Example:"
        echo "  export ENVIRONMENT=production"
        echo "  export LOG_LEVEL=info"
        exit 1
    fi
    
    print_success "Environment variables validated"
}

# Set default values for optional variables
set_defaults() {
    print_header "Setting defaults for optional variables..."
    
    # Parse optional vars in format NAME:DEFAULT
    for var_spec in "${OPTIONAL_ENV_VARS[@]}"; do
        IFS=':' read -r var_name var_default <<< "$var_spec"
        if [ -z "${!var_name}" ]; then
            export "$var_name=$var_default"
        fi
    done
    
    print_success "Defaults applied"
}

# Run database migrations (if enabled)
run_migrations() {
    if [ "$RUN_MIGRATIONS" = "true" ]; then
        print_header "Running database migrations..."
        
        # Example for Node.js (adjust for your framework)
        if command -v npm &> /dev/null; then
            npm run migrate || {
                print_error "Migrations failed"
                exit 1
            }
        fi
        
        print_success "Migrations completed"
    fi
}

# Display startup information
display_info() {
    print_header "Application Configuration"
    echo "Environment:     $ENVIRONMENT"
    echo "Node Environment: $NODE_ENV"
    echo "Log Level:       $LOG_LEVEL"
    echo "Port:            $PORT"
    echo ""
}

# Health check endpoint availability
check_health_endpoint() {
    print_header "Checking health endpoint..."
    
    # Give app 5 seconds to start
    sleep 2
    
    for i in {1..5}; do
        if curl -f -s http://localhost:${PORT}/health >/dev/null 2>&1; then
            print_success "Health endpoint available"
            return 0
        fi
        echo "  Attempt $i/5..."
        sleep 1
    done
    
    print_warning "Health endpoint not responding (app may still be starting)"
}

# ============================================================================
# MAIN ENTRYPOINT
# ============================================================================

main() {
    print_header "Starting Node.js Application"
    echo ""
    
    # Validate configuration
    validate_env
    set_defaults
    display_info
    
    # Run initialization
    run_migrations
    
    print_success "Entrypoint validation passed"
    echo ""
    print_header "Executing: $@"
    echo ""
    
    # Replace current shell with application process (PID 1)
    exec "$@"
}

# Trap signals for graceful shutdown
trap 'print_warning "Received signal, shutting down..."; exit 0' SIGTERM SIGINT

# Execute main function with all arguments
main "$@"
