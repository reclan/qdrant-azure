variable "environment_name" {
  description = "Name used for resource group and to prefix resources"
  type        = string
}

variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name to create/use (defaults to <environment_name>-rg)"
  type        = string
  default     = null
}

variable "location" {
  description = "Primary location for all resources"
  type        = string
  default     = "eastus"
}

variable "address_prefix" {
  description = "VNet address space"
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_prefix" {
  description = "Infrastructure subnet address prefix"
  type        = string
  default     = "10.0.0.0/23"
}

variable "storage_sku" {
  description = "Storage account SKU"
  type        = string
  default     = "Premium_LRS"
}

variable "storage_name" {
  description = "Storage account name; defaults to environment_name (must be globally unique, lowercase, 3-24 chars)"
  type        = string
  default     = null
}

variable "share_name" {
  description = "Azure Files share name"
  type        = string
  default     = null
}

variable "http_cpu" {
  description = "CPU for HTTP container app"
  type        = number
  default     = 1
}

variable "http_memory" {
  description = "Memory for HTTP container app"
  type        = string
  default     = "2Gi"
}

variable "grpc_cpu" {
  description = "CPU for gRPC container app"
  type        = number
  default     = 2
}

variable "grpc_memory" {
  description = "Memory for gRPC container app"
  type        = string
  default     = "4Gi"
}
