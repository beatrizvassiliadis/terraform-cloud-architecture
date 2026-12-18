output "vm_ips" {
  description = "Public IPs of the created VMs in Azure by region"
  value       = { for k, vm in azurerm_linux_virtual_machine.vm : k => vm.public_ip_address }
}

check "validate_regions_and_vms" {
  assert {
    condition     = length(azurerm_linux_virtual_machine.vm) > 0
    error_message = "At least one Azure Virtual Machine must be configured across the target regions."
  }
}

