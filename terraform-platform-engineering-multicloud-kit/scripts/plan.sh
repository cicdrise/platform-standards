#!/usr/bin/env bash
# plan.sh — Run terraform plan for a given environment
# Usage: ./scripts/plan.sh [environment]
# Requires: AWS_OIDC or environment credentials configured externally

set -euo pipefail

ENVIRONMENT="${1:-dev}"
ENV_DIR="environments/${ENVIRONMENT}"

if [[ ! -d "${ENV_DIR}" ]]; then
  echo "ERROR: Environment directory not found: ${ENV_DIR}"
  exit 1
fi

echo "==> Terraform plan for environment: ${ENVIRONMENT}"

cd "${ENV_DIR}"

echo ""
echo "[1/2] Terraform init"
terraform init \
  -backend-config="${TF_BACKEND_CONFIG_FILE:-backend.hcl}" \
  -input=false

echo ""
echo "[2/2] Terraform plan"
terraform plan -out=tfplan -input=false

echo ""
echo "==> Plan saved to ${ENV_DIR}/tfplan"
echo "    To apply: ./scripts/apply.sh ${ENVIRONMENT}"
