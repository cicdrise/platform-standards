# Onboarding Guide — New Project

## Step 1 — Copy Environment Template

```bash
cp -r environments/dev environments/dev-myproject
```

## Step 2 — Configure Backend

Create a `backend.hcl` file (never commit this):

```hcl
# AWS example
bucket         = "myapp-prod-tfstate"
key            = "myproject/prod/terraform.tfstate"
region         = "eu-west-1"
dynamodb_table = "myapp-prod-tfstate-lock"
encrypt        = true
```

## Step 3 — Set Variables

Edit `terraform.tfvars` (non-sensitive values only):

```hcl
environment = "dev"
project     = "myproject"
team        = "platform"
cost_center = "CC-001"
region      = "eu-west-1"
```

## Step 4 — Validate Locally

```bash
./scripts/validate.sh dev
```

## Step 5 — Plan

```bash
./scripts/plan.sh dev
```

## Step 6 — Commit and Push

All applies to uat and prod MUST go through the CI/CD pipeline.
