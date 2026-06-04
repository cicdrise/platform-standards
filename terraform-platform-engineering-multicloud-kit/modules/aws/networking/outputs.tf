output "vpc_id" {
  description = "The ID of the created VPC"
  value       = aws_vpc.this.id
}

output "private_subnet_ids" {
  description = "Map of private subnet IDs keyed by subnet name"
  value       = { for k, v in aws_subnet.private : k => v.id }
}

output "public_subnet_ids" {
  description = "Map of public subnet IDs keyed by subnet name"
  value       = { for k, v in aws_subnet.public : k => v.id }
}
