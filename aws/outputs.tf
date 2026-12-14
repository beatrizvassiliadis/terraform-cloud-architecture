output "vm_ip" {
  description = "Public IP of the EC2 instance created with the local module"
  value       = aws_instance.vm.public_ip
}
