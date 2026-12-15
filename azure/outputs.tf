output "vm_ips" {
  description = "Public IPs of the created VMs in Azure by region"
  value       = { for k, vm in azurerm_linux_virtual_machine.vm : k => vm.public_ip_address }
}
