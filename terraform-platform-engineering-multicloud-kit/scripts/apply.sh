#!/usr/bin/env bash
# apply.sh — Apply a saved terraform plan for a given environment
# Usage: ./scripts/apply.sh [environment]
# IMPORTANT: Production apply must only run via CI/CD pipeline

set -euo pipefail

ENVIRONMENT="${1:-dev}"
ENV_DIR="environments/${ENVIRONMENT}"

if [[ ! -d "${ENV_DIR}" ]]; then
  echo "ERROR: Environment directory not found: ${ENV_DIR}"
  exit 1
fi

if [[ "${ENVIRONMENT}" == "prod" && -z "${CI:-}" ]]; then
  echo "ERROR: Production apply is NOT allowed outside CI/CD pipeline."
  echo "       Set CI=true only if this is running inside an approved pipeline."
  exit 1
fi

PLAN_FILE="${ENV_DIR}/tfplan"

if [[ ! -f "${PLAN_FILE}" ]]; then
  echo "ERROR: No plan file found at ${PLAN_FILE}"
  echo "       Run ./scripts/plan.sh ${ENVIRONMENT} first"
  exit 1
fi

echo "==> Terraform apply for environment: ${ENVIRONMENT}"
cd "${ENV_DIR}"
terraform apply tfplan

echo ""
echo "==> Apply complete for environment: ${ENVIRONMENT}"
