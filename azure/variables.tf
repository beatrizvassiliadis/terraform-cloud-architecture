variable "location" {
  description = "Region where the resources will be created"
  type        = string
  default     = "France Central"
}

variable "environment" {
  description = "Environment name (e.g., dev, staging, prod)"
  type        = string
  default     = "dev"
}


