#!/usr/bin/env bash
# validate.sh — Run full local validation suite before committing
# Usage: ./scripts/validate.sh [environment]
# Example: ./scripts/validate.sh dev

set -euo pipefail

ENVIRONMENT="${1:-dev}"
ENV_DIR="environments/${ENVIRONMENT}"

echo "==> Running validation for environment: ${ENVIRONMENT}"

echo ""
echo "[1/4] terraform fmt (recursive)"
terraform fmt -check -recursive

echo ""
echo "[2/4] terraform validate (${ENV_DIR})"
cd "${ENV_DIR}"
terraform init -backend=false -input=false
terraform validate
cd - > /dev/null

echo ""
echo "[3/4] tflint"
if command -v tflint &> /dev/null; then
  tflint --recursive
else
  echo "WARN: tflint not installed — skipping"
fi

echo ""
echo "[4/4] checkov security scan"
if command -v checkov &> /dev/null; then
  checkov -d . --framework terraform --hard-fail-on HIGH,CRITICAL
else
  echo "WARN: checkov not installed — skipping"
fi

echo ""
echo "==> All checks passed"
