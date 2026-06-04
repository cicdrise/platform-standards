# Module: gcp/networking

Creates a GCP VPC network with private subnetworks.

## Usage

```hcl
module "networking" {
  source      = "../../modules/gcp/networking"
  environment = "dev"
  project     = "myapp"
  project_id  = "my-gcp-project-id"

  private_subnets = {
    "app"  = { cidr = "10.0.1.0/24", region = "europe-west1" }
    "data" = { cidr = "10.0.2.0/24", region = "europe-west1" }
  }

  labels = {
    environment = "dev"
    project     = "myapp"
    team        = "platform"
    managed-by  = "terraform"
    cost-center = "cc-001"
  }
}
```

## Inputs

| Name | Description | Type | Required |
|---|---|---|---|
| `environment` | Deployment environment | `string` | yes |
| `project` | Project name | `string` | yes |
| `project_id` | GCP project ID | `string` | yes |
| `private_subnets` | Private subnets map | `map(object)` | no |
| `labels` | Common resource labels | `map(string)` | no |

## Outputs

| Name | Description |
|---|---|
| `network_id` | VPC network ID |
| `network_name` | VPC network name |
| `private_subnet_ids` | Map of private subnetwork IDs |
