resource "azurerm_linux_virtual_machine" "vm" {
  depends_on            = [azurerm_network_interface_security_group_association.nisga]
  name                  = "vm-terraform-${var.environment}"
  resource_group_name   = azurerm_resource_group.resource_group.name
  location              = var.location
  size                  = "Standard_D2s_v3"
  admin_username        = "terraform"
  network_interface_ids = [azurerm_network_interface.nic.id]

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

  tags = local.common_tags
}

resource "azurerm_resource_group" "resource_group" {
  name     = "rg-remote-modules-${var.environment}"
  location = var.location

  tags = local.common_tags
}

resource "azurerm_network_interface" "nic" {
  name                = "nic-terraform-${var.environment}"
  location            = var.location
  resource_group_name = azurerm_resource_group.resource_group.name

  ip_configuration {
    name                          = "ipconfig1-${var.environment}"
    subnet_id                     = module.network.vnet_subnets[0]
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.public_ip.id
  }

  tags = local.common_tags
}

resource "azurerm_network_interface_security_group_association" "nisga" {
  network_interface_id      = azurerm_network_interface.nic.id
  network_security_group_id = azurerm_network_security_group.nsg.id
}
