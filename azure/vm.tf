resource "azurerm_resource_group" "resource_group" {
  for_each = var.location

  name     = "rg-remote-modules-${var.environment}-${each.key}"
  location = each.value

  tags = local.common_tags
}

resource "azurerm_network_interface" "nic" {
  for_each = var.location

  name                = "nic-terraform-${var.environment}-${each.key}"
  location            = each.value
  resource_group_name = azurerm_resource_group.resource_group[each.key].name

  ip_configuration {
    name                          = "ipconfig1-${var.environment}"
    subnet_id                     = module.network[each.key].vnet_subnets[0]
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.public_ip[each.key].id
  }

  tags = local.common_tags
}

resource "azurerm_network_interface_security_group_association" "nisga" {
  for_each = var.location

  network_interface_id      = azurerm_network_interface.nic[each.key].id
  network_security_group_id = azurerm_network_security_group.nsg[each.key].id
}

resource "azurerm_linux_virtual_machine" "vm" {
  for_each = var.location

  depends_on            = [azurerm_network_interface_security_group_association.nisga]
  name                  = "vm-terraform-${var.environment}-${each.key}"
  resource_group_name   = azurerm_resource_group.resource_group[each.key].name
  location              = each.value
  size                  = "Standard_B1s"
  admin_username        = "terraform"
  network_interface_ids = [azurerm_network_interface.nic[each.key].id]

  admin_ssh_key {
    username   = "terraform"
    public_key = file("~/.ssh/id_rsa_azure.pub")
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }

  tags = merge(local.common_tags, {
    Name = "vm-terraform-${var.environment}-${each.key}"
  })
}
