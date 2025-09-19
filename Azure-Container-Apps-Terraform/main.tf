locals {
  # Derive a valid storage account name from environment_name if not provided: lowercase alphanumerics only
  storage_name_effective = coalesce(var.storage_name, lower(replace(replace(replace(replace(replace(var.environment_name, "-", ""), "_", ""), " ", ""), ".", ""), "/", "")))
  share_name_effective   = coalesce(var.share_name, format("%sqdrantazfiles", var.environment_name))
  rg_name                = coalesce(var.resource_group_name, format("%s-rg", var.environment_name))
}

resource "azurerm_resource_group" "rg" {
  name     = local.rg_name
  location = var.location
}

# Storage account for Azure Files (FileStorage kind for Premium)
resource "azurerm_storage_account" "sa" {
  name                            = local.storage_name_effective
  resource_group_name             = azurerm_resource_group.rg.name
  location                        = azurerm_resource_group.rg.location
  account_tier                    = "Premium"
  account_replication_type        = split("_", var.storage_sku)[1] // e.g., Premium_LRS -> LRS
  account_kind                    = "FileStorage"

  lifecycle {
    ignore_changes = [
      tags
    ]
  }
}

resource "azurerm_storage_share" "files" {
  name                 = local.share_name_effective
  storage_account_id   = azurerm_storage_account.sa.id
  quota                = 100
}

# VNet and Subnet for Container Apps Environment infrastructure
resource "azurerm_virtual_network" "vnet" {
  name                = "${var.environment_name}-infra-vnet"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  address_space       = [var.address_prefix]
}

resource "azurerm_subnet" "infra" {
  name                 = "infrasubnet"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = [var.subnet_prefix]
  # For Container Apps environment infra subnet, no delegation required in latest API; infra subnet will be used by environment.
}

# Log Analytics workspace is optional for ACA; Bicep used azure-monitor destination without explicit LA workspace
# In latest azurerm, managed environment requires workspace_id if log analytics enabled, otherwise can omit and use default-diagnostics. We'll not configure workspace to stay close to Bicep minimal.

resource "azurerm_container_app_environment" "env" {
  name                = var.environment_name
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  infrastructure_subnet_id = azurerm_subnet.infra.id
}

# Attach Azure Files share as environment storage
resource "azurerm_container_app_environment_storage" "qdrant_storage" {
  name                         = "qdrantstoragemount"
  container_app_environment_id = azurerm_container_app_environment.env.id
  account_name                 = azurerm_storage_account.sa.name
  share_name                   = azurerm_storage_share.files.name
  access_key                   = azurerm_storage_account.sa.primary_access_key
  access_mode                  = "ReadWrite"
}

locals {
  qdrant_image = "qdrant/qdrant"
}

# HTTP container app (port 6333)
resource "azurerm_container_app" "qdrant_http" {
  name                         = "${var.environment_name}http"
  container_app_environment_id = azurerm_container_app_environment.env.id
  resource_group_name          = azurerm_resource_group.rg.name
  revision_mode                = "Single"

  ingress {
    external_enabled = true
    target_port      = 6333
    transport        = "auto"

    traffic_weight {
      latest_revision = true
      percentage      = 100
    }
  }

  template {
    min_replicas = 1
    max_replicas = 1

    volume {
      name         = "qdrantstoragevol"
      storage_name = azurerm_container_app_environment_storage.qdrant_storage.name
      storage_type = "AzureFile"
    }

    container {
      name   = "qdrantapicontainerapp"
      image  = local.qdrant_image
      cpu    = var.http_cpu
      memory = var.http_memory

      volume_mounts {
        name = "qdrantstoragevol"
        path = "/qdrant/storage"
      }
    }
  }
}

# gRPC container app (TCP 6334)
resource "azurerm_container_app" "qdrant_grpc" {
  name                         = "${var.environment_name}grpc"
  container_app_environment_id = azurerm_container_app_environment.env.id
  resource_group_name          = azurerm_resource_group.rg.name
  revision_mode                = "Single"

  ingress {
    external_enabled = true
    target_port      = 6334
    exposed_port     = 6334
    transport        = "tcp"

    traffic_weight {
      latest_revision = true
      percentage      = 100
    }
  }

  template {
    min_replicas = 1
    max_replicas = 1

    volume {
      name         = "qdrantstoragevol"
      storage_name = azurerm_container_app_environment_storage.qdrant_storage.name
      storage_type = "AzureFile"
    }

    container {
      name   = "qdrantdbcontainerapp"
      image  = local.qdrant_image
      cpu    = var.grpc_cpu
      memory = var.grpc_memory

      volume_mounts {
        name = "qdrantstoragevol"
        path = "/qdrant/storage"
      }
    }
  }
}
