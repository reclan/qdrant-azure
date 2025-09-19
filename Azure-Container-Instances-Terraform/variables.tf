variable "environment_name" {
  description = "Name used for resource group and to prefix resources"
  type        = string
  default     = "qdrantazure"
}

variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "location" {
  description = "Primary location for all resources"
  type        = string
  default     = "eastus"
}

variable "container_memory_gb" {
  description = "Memory (in GB) of the container"
  type        = number
  default     = 16
}

variable "container_cpu_core" {
  description = "CPU cores of the container"
  type        = number
  default     = 4
}

variable "storage_file_share_name" {
  description = "Name of the Azure Storage file share to be created"
  type        = string
  default     = "aciqdrantshare"
}

variable "image_name" {
  description = "Name of the image to be pulled from Docker Hub"
  type        = string
  default     = "qdrant/qdrant:latest"
}

variable "container_volume_mount_name" {
  description = "Name of the ACI container volume"
  type        = string
  default     = "azqdrantvolume"
}

variable "dns_name_label" {
  description = "DNS name label for the container group"
  type        = string
  default     = "qdrant-aci-dns"
}

variable "create_vnet" {
  description = "Whether to create a VNet and Subnet for private networking"
  type        = bool
  default     = false
}

variable "vnet_name" {
  description = "Name of the VNet to create (if create_vnet is true)"
  type        = string
  default     = null
}

variable "subnet_name" {
  description = "Name of the Subnet to create (if create_vnet is true)"
  type        = string
  default     = null
}

variable "address_prefix" {
  description = "VNet address space (if create_vnet is true)"
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_prefix" {
  description = "Subnet address prefix (if create_vnet is true)"
  type        = string
  default     = "10.0.0.0/23"
}

variable "registry_server" {
  description = "Container registry server (e.g., bcaddev.azurecr.io)"
  type        = string
  default     = null
}

variable "registry_username" {
  description = "Container registry username"
  type        = string
  default     = null
}

variable "registry_password" {
  description = "Container registry password"
  type        = string
  default     = null
  sensitive   = true
}