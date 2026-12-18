resource "azurerm_resource_group" "rg" {
  name     = "rg-multicloud-${var.environment}"
  location = var.azure_location

  tags = local.common_tags
}

resource "azurerm_virtual_network" "azure_vnet" {
  name                = "vnet-multicloud-${var.environment}"
  location            = var.azure_location
  resource_group_name = azurerm_resource_group.rg.name
  address_space       = ["10.1.0.0/16"]

  tags = local.common_tags
}

resource "azurerm_subnet" "azure_subnet" {
  name                 = "subnet-multicloud-${var.environment}"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.azure_vnet.name
  address_prefixes     = ["10.1.1.0/24"]
}

resource "azurerm_public_ip" "azure_ip" {
  name                = "pip-multicloud-${var.environment}"
  resource_group_name = azurerm_resource_group.rg.name
  location            = var.azure_location
  allocation_method   = "Static"
  sku                 = "Standard"

  tags = local.common_tags
}

resource "azurerm_network_security_group" "azure_nsg" {
  name                = "nsg-multicloud-${var.environment}"
  location            = var.azure_location
  resource_group_name = azurerm_resource_group.rg.name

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

resource "azurerm_subnet_network_security_group_association" "azure_snsga" {
  subnet_id                 = azurerm_subnet.azure_subnet.id
  network_security_group_id = azurerm_network_security_group.azure_nsg.id
}

resource "azurerm_network_interface" "azure_nic" {
  name                = "nic-multicloud-${var.environment}"
  location            = var.azure_location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = azurerm_subnet.azure_subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.azure_ip.id
  }

  tags = local.common_tags
}

resource "azurerm_network_interface_security_group_association" "azure_nisga" {
  network_interface_id      = azurerm_network_interface.azure_nic.id
  network_security_group_id = azurerm_network_security_group.azure_nsg.id
}

resource "azurerm_linux_virtual_machine" "azure_vm" {
  depends_on            = [azurerm_network_interface_security_group_association.azure_nisga]
  name                  = "azure-vm-${var.environment}"
  resource_group_name   = azurerm_resource_group.rg.name
  location              = var.azure_location
  size                  = "Standard_B1s"
  admin_username        = "terraform"
  network_interface_ids = [azurerm_network_interface.azure_nic.id]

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
