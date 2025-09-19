output "resource_group_name" {
  value       = azurerm_resource_group.rg.name
  description = "Resource group name"
}

output "container_apps_environment_name" {
  value       = azurerm_container_app_environment.env.name
  description = "Container Apps managed environment name"
}

output "qdrant_http_fqdn" {
  value       = try(azurerm_container_app.qdrant_http.ingress[0].fqdn, null)
  description = "Public FQDN for the HTTP (6333) container app"
}

output "qdrant_grpc_fqdn" {
  value       = try(azurerm_container_app.qdrant_grpc.ingress[0].fqdn, null)
  description = "Public FQDN for the gRPC (6334) container app"
}

output "storage_account_name" {
  value       = azurerm_storage_account.sa.name
  description = "Storage account name"
}

output "file_share_name" {
  value       = azurerm_storage_share.files.name
  description = "Azure Files share name"
}
