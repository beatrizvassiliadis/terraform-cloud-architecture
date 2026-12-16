variable "cidr_vpc" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "cidr_subnet" {
  description = "CIDR block for the subnet"
  type        = string
}

variable "environment" {
  description = "Project environment (ex: dev, staging, prod)"
  type        = string
}

variable "ingress_ports" {
  description = "List of inbound ports to allow in the security group"
  type        = list(number)
  default     = [22, 80, 443]
}
