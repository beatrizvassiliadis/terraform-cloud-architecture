variable "location" {
  description = "Region where the resources will be created"
  type        = map(string)
  default = {
    "eastus"      = "East US"
    "eastus2"     = "East US 2"
    "westeurope"  = "West Europe"
    "northeurope" = "North Europe"
  }
}

variable "environment" {
  description = "Environment name (e.g., dev, staging, prod)"
  type        = string
  default     = "dev"
}


