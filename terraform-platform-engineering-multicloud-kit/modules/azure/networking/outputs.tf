output "resource_group_name" {
  description = "Name of the created resource group"
  value       = azurerm_resource_group.this.name
}

output "vnet_id" {
  description = "The ID of the created Virtual Network"
  value       = azurerm_virtual_network.this.id
}

output "private_subnet_ids" {
  description = "Map of private subnet IDs keyed by subnet name"
  value       = { for k, v in azurerm_subnet.private : k => v.id }
}
