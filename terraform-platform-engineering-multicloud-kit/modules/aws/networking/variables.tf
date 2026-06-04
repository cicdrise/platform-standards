variable "environment" {
  description = "Deployment environment (dev, uat, prod)"
  type        = string
}

variable "project" {
  description = "Project name used in resource naming"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "private_subnets" {
  description = "Map of private subnets with cidr and availability zone"
  type = map(object({
    cidr = string
    az   = string
  }))
  default = {}
}

variable "public_subnets" {
  description = "Map of public subnets with cidr and availability zone"
  type = map(object({
    cidr = string
    az   = string
  }))
  default = {}
}

variable "tags" {
  description = "Common tags applied to all resources"
  type        = map(string)
  default     = {}
}
