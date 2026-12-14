terraform {
  required_version = ">= 1.3.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.110"
    }
  }

  # Remote backend commented out for local testing
  # backend "azurerm" {
  #   resource_group_name  = "rg-terraform-state"
  #   storage_account_name = "beatrizterraformstate"
  #   container_name       = "tfstate"
  #   key                  = "azure-vm-remote-modules/terraform.tfstate"
  # }
}

provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
  }
}

module "network" {
  source  = "Azure/network/azurerm"
  version = "5.2.0"

  resource_group_name = azurerm_resource_group.resource_group.name
  use_for_each        = true
  subnet_names        = ["subnet-${var.environment}"]
  vnet_name           = "vnet-${var.environment}"
  tags                = local.common_tags

  depends_on = [azurerm_resource_group.resource_group]
}
