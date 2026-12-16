terraform {
  required_version = ">= 1.3.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  /*
  backend "s3" {
    bucket = "terraform-state"
    key    = "aws-vm-local-modules/terraform.tfstate"
    region = "eu-north-1"
  }
  */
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

provider "aws" {
  alias  = "frankfurt"
  region = "eu-central-1"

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

resource "aws_s3_bucket" "bucket" {
  bucket = "bucket-north-2026"
}


resource "aws_s3_bucket" "bucket_frankfurt" {
  provider   = aws.frankfurt
  bucket     = "bucket-frankfurt-2026"
  depends_on = [aws_s3_bucket.bucket]

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags]
  }
}

variable "enable_backup" {
  description = "Enable or disable the creation of the backup S3 bucket"
  type        = bool
  default     = true
}


resource "aws_s3_bucket" "backup" {
  count  = var.enable_backup ? 1 : 0
  bucket = "bucket-backup-${var.environment}"
}


