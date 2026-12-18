output "aws_vm_public_ip" {
  description = "Public IP of the AWS EC2 instance"
  value       = aws_instance.aws_vm.public_ip
}

output "azure_vm_public_ip" {
  description = "Public IP of the Azure Virtual Machine"
  value       = azurerm_linux_virtual_machine.azure_vm.public_ip_address
}
