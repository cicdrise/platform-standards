variable "environment" {
  description = "Deployment environment (dev, uat, prod)"
  type        = string
}

variable "project" {
  description = "Project name used in resource naming"
  type        = string
}

variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "private_subnets" {
  description = "Map of private subnets with cidr and region"
  type = map(object({
    cidr   = string
    region = string
  }))
  default = {}
}

variable "labels" {
  description = "Common labels applied to all resources"
  type        = map(string)
  default     = {}
}
