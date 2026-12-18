resource "azurerm_virtual_network" "vnet" {
  for_each = var.location

  name                = "vnet-${var.environment}-${each.key}"
  location            = each.value
  resource_group_name = azurerm_resource_group.resource_group[each.key].name
  address_space       = ["10.0.0.0/16"]

  tags = local.common_tags
}

resource "azurerm_subnet" "subnet" {
  for_each = var.location

  name                 = "subnet-${var.environment}"
  resource_group_name  = azurerm_resource_group.resource_group[each.key].name
  virtual_network_name = azurerm_virtual_network.vnet[each.key].name
  address_prefixes     = ["10.0.1.0/24"]
}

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

  subnet_id                 = azurerm_subnet.subnet[each.key].id
  network_security_group_id = azurerm_network_security_group.nsg[each.key].id
}
