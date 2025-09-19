locals {
  resource_token = lower(substr(sha256("${data.azurerm_subscription.current.subscription_id}${var.environment_name}${var.location}"), 0, 8))
  rg_name        = "rg${var.environment_name}"
  storage_name   = "st${local.resource_token}"
  aci_name       = "aci${local.resource_token}"
  vnet_name      = coalesce(var.vnet_name, "${var.environment_name}-vnet")
  subnet_name    = coalesce(var.subnet_name, "aci-subnet")
}

data "azurerm_subscription" "current" {}

resource "azurerm_resource_group" "rg" {
  name     = local.rg_name
  location = var.location
}

resource "azurerm_storage_account" "sa" {
  name                     = local.storage_name
  resource_group_name      = azurerm_resource_group.rg.name
  location                 = azurerm_resource_group.rg.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  account_kind             = "StorageV2"

  lifecycle {
    ignore_changes = [
      tags
    ]
  }
}

resource "azurerm_storage_share" "files" {
  name                 = var.storage_file_share_name
  storage_account_id   = azurerm_storage_account.sa.id
  quota                = 100
}

# Conditional VNet and Subnet for private networking
resource "azurerm_virtual_network" "vnet" {
  count               = var.create_vnet ? 1 : 0
  name                = local.vnet_name
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  address_space       = [var.address_prefix]
}

resource "azurerm_subnet" "subnet" {
  count                = var.create_vnet ? 1 : 0
  name                 = local.subnet_name
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet[0].name
  address_prefixes     = [var.subnet_prefix]
}

resource "azurerm_container_group" "aci" {
  name                = local.aci_name
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  os_type             = "Linux"
#  restart_policy      = "OnFailure"

  # ip_address_type = var.create_vnet ? "Private" : "Public"
  # dns_name_label  = var.create_vnet ? null : var.dns_name_label
  # subnet_ids      = var.create_vnet ? [azurerm_subnet.subnet[0].id] : null

  ip_address_type = "Public"
  dns_name_label  = var.dns_name_label
  dns_name_label_reuse_policy = "Unsecure"

  # image_registry_credential {
  #   server   = var.registry_server
  #   username = var.registry_username
  #   password = var.registry_password
  # }

  container {
    name   = var.environment_name
    image  = var.image_name
    cpu    = var.container_cpu_core
    memory = var.container_memory_gb

    ports {
      port     = 80
      protocol = "TCP"
    }

    ports {
      port     = 6333
      protocol = "TCP"
    }

    ports {
      port     = 6334
      protocol = "TCP"
    }

    # volume {
    #   name       = var.container_volume_mount_name
    #   mount_path = "/qdrant/storage"

    #   storage_account_name = azurerm_storage_account.sa.name
    #   storage_account_key  = azurerm_storage_account.sa.primary_access_key
    #   share_name           = azurerm_storage_share.files.name
    # }
  }
}