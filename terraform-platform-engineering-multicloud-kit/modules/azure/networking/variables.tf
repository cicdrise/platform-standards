variable "environment" {
  description = "Deployment environment (dev, uat, prod)"
  type        = string
}

variable "project" {
  description = "Project name used in resource naming"
  type        = string
}

variable "location" {
  description = "Azure region for resource deployment"
  type        = string
}

variable "vnet_cidr" {
  description = "CIDR block for the Virtual Network"
  type        = string
}

variable "private_subnets" {
  description = "Map of private subnets with cidr block"
  type = map(object({
    cidr = string
  }))
  default = {}
}

variable "tags" {
  description = "Common tags applied to all resources"
  type        = map(string)
  default     = {}
}
