variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "prod"
}

variable "project" {
  description = "Project name"
  type        = string
}

variable "team" {
  description = "Owning team name"
  type        = string
}

variable "cost_center" {
  description = "Cost center code for billing"
  type        = string
}

variable "region" {
  description = "Primary cloud region"
  type        = string
}
