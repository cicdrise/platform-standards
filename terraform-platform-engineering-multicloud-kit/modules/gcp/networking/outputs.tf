output "network_id" {
  description = "The ID of the created VPC network"
  value       = google_compute_network.this.id
}

output "network_name" {
  description = "The name of the created VPC network"
  value       = google_compute_network.this.name
}

output "private_subnet_ids" {
  description = "Map of private subnetwork IDs keyed by subnet name"
  value       = { for k, v in google_compute_subnetwork.private : k => v.id }
}
