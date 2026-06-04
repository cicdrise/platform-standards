# Module: aws/networking

Creates an AWS VPC with private and public subnets.

## Usage

```hcl
module "networking" {
  source      = "../../modules/aws/networking"
  environment = "dev"
  project     = "myapp"
  vpc_cidr    = "10.0.0.0/16"

  private_subnets = {
    "a" = { cidr = "10.0.1.0/24", az = "eu-west-1a" }
    "b" = { cidr = "10.0.2.0/24", az = "eu-west-1b" }
  }

  public_subnets = {
    "a" = { cidr = "10.0.101.0/24", az = "eu-west-1a" }
  }

  tags = {
    environment = "dev"
    project     = "myapp"
    team        = "platform"
    managed-by  = "terraform"
    cost-center = "CC-001"
  }
}
```

## Inputs

| Name | Description | Type | Required |
|---|---|---|---|
| `environment` | Deployment environment | `string` | yes |
| `project` | Project name | `string` | yes |
| `vpc_cidr` | VPC CIDR block | `string` | yes |
| `private_subnets` | Private subnets map | `map(object)` | no |
| `public_subnets` | Public subnets map | `map(object)` | no |
| `tags` | Common resource tags | `map(string)` | no |

## Outputs

| Name | Description |
|---|---|
| `vpc_id` | VPC ID |
| `private_subnet_ids` | Map of private subnet IDs |
| `public_subnet_ids` | Map of public subnet IDs |
