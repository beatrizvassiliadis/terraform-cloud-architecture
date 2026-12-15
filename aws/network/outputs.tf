output "subnet_ids" {
  description = "List of IDs of the created subnets"
  value       = aws_subnet.subnet[*].id
}

output "security_group_id" {
  value = aws_security_group.security_group.id
}
