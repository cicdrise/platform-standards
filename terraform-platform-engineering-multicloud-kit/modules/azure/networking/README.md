# Module: azure/networking

Creates an Azure Resource Group, Virtual Network, and private subnets.

## Usage

```hcl
module "networking" {
  source      = "../../modules/azure/networking"
  environment = "dev"
  project     = "myapp"
  location    = "westeurope"
  vnet_cidr   = "10.0.0.0/16"

  private_subnets = {
    "app"  = { cidr = "10.0.1.0/24" }
    "data" = { cidr = "10.0.2.0/24" }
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
| `location` | Azure region | `string` | yes |
| `vnet_cidr` | VNet CIDR block | `string` | yes |
| `private_subnets` | Private subnets map | `map(object)` | no |
| `tags` | Common resource tags | `map(string)` | no |

## Outputs

| Name | Description |
|---|---|
| `resource_group_name` | Resource group name |
| `vnet_id` | Virtual Network ID |
| `private_subnet_ids` | Map of private subnet IDs |
