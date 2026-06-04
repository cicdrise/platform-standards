terraform {
  required_version = "~> 1.8"
  backend "s3" {
    # Injected at init time via -backend-config
    # aws s3 bucket for tfstate
  }
}

# Example: call reusable modules
# module "networking" {
#   source      = "../../modules/aws/networking"
#   environment = var.environment
#   project     = var.project
# }
