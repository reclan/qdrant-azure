output "resource_group_name" {
  value       = azurerm_resource_group.rg.name
  description = "Resource group name"
}

output "storage_account_name" {
  value       = azurerm_storage_account.sa.name
  description = "Storage account name"
}

output "file_share_name" {
  value       = azurerm_storage_share.files.name
  description = "Azure Files share name"
}

output "container_group_name" {
  value       = azurerm_container_group.aci.name
  description = "Container group name"
}

output "container_group_fqdn" {
  value       = var.create_vnet ? null : azurerm_container_group.aci.fqdn
  description = "Public FQDN of the container group (null if private)"
}