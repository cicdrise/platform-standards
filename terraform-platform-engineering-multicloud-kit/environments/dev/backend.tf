# Backend configuration is injected at init time
# Run: terraform init -backend-config=backend.hcl
# Never hardcode bucket names, keys, or regions here

terraform {
  backend "s3" {}
}
