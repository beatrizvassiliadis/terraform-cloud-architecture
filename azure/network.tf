resource "azurerm_public_ip" "public_ip" {
  for_each = var.location

  name                = "public-ip-terraform-${var.environment}-${each.key}"
  resource_group_name = azurerm_resource_group.resource_group[each.key].name
  location            = each.value
  allocation_method   = "Static"
  sku                 = "Standard"

  tags = local.common_tags
}

resource "azurerm_network_security_group" "nsg" {
  for_each = var.location

  name                = "nsg-terraform-${var.environment}-${each.key}"
  location            = each.value
  resource_group_name = azurerm_resource_group.resource_group[each.key].name

  security_rule {
    name                       = "SSH"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  tags = local.common_tags
}

resource "azurerm_subnet_network_security_group_association" "snsga" {
  for_each = var.location

  subnet_id                 = module.network[each.key].vnet_subnets[0]
  network_security_group_id = azurerm_network_security_group.nsg[each.key].id
}
