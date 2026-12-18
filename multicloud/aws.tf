module "aws_network" {
  source = "../aws/network"

  cidr_vpc    = "10.0.0.0/16"
  cidr_subnet = "10.0.1.0/24"
  environment = var.environment
}

resource "aws_key_pair" "aws_key" {
  key_name   = "aws-multicloud-key-${var.environment}"
  public_key = file("~/.ssh/id_rsa_azure.pub")
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

resource "aws_instance" "aws_vm" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = "t3.micro"
  key_name                    = aws_key_pair.aws_key.key_name
  subnet_id                   = module.aws_network.subnet_ids[0]
  vpc_security_group_ids      = [module.aws_network.security_group_id]
  associate_public_ip_address = true

  tags = {
    Name = "aws-vm-${var.environment}"
  }
}
