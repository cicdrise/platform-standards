# Azure Networking Module
# Creates Resource Group, Virtual Network, and subnets

resource "azurerm_resource_group" "this" {
  name     = "${var.project}-${var.environment}-rg-network"
  location = var.location

  tags = var.tags
}

resource "azurerm_virtual_network" "this" {
  name                = "${var.project}-${var.environment}-vnet"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  address_space       = [var.vnet_cidr]

  tags = var.tags
}

resource "azurerm_subnet" "private" {
  for_each = var.private_subnets

  name                 = "${var.project}-${var.environment}-snet-private-${each.key}"
  resource_group_name  = azurerm_resource_group.this.name
  virtual_network_name = azurerm_virtual_network.this.name
  address_prefixes     = [each.value.cidr]
}
