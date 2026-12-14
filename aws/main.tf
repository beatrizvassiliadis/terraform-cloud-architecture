terraform {
  required_version = ">= 1.3.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }


  backend "s3" {
    bucket = "terraform-state"
    key    = "aws-vm-local-modules/terraform.tfstate"
    region = "eu-north-1"
  }

}

provider "aws" {
  region = "eu-north-1"

  default_tags {
    tags = {
      owner      = "Beatriz Vassiliadis"
      managed_by = "Terraform"
    }
  }
}

module "network" {
  source = "./network"

  cidr_vpc    = "10.0.0.0/16"
  cidr_subnet = "10.0.1.0/24"
  environment = var.environment
}