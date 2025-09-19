# Azure Container Instances - Terraform

This folder provides a Terraform equivalent of the Bicep deployment in `Azure-Container-Instances/` to deploy Qdrant on Azure Container Instances with Azure Files persistent storage.

## What it creates

- Resource Group: `rg<environment_name>`
- Storage Account (Standard LRS, StorageV2) and Azure Files share
- Container Group with one Qdrant container:
  - Ports: 80 (HTTP), 6333 (gRPC)
  - Volume mount: Azure Files at `/qdrant/storage`
  - Public IP with DNS name label

## Variables

Key variables (see `variables.tf`):

- environment_name (default: qdrantazure)
- location (default: eastus)
- container_memory_gb (default: 16)
- container_cpu_core (default: 4)
- storage_file_share_name (default: aciqdrantshare)
- image_name (default: qdrant/qdrant:latest)
- dns_name_label (default: qdrant-aci-dns)
- create_vnet (default: false) - Whether to create VNet/Subnets for private networking
- vnet_name (optional) - VNet name if create_vnet is true
- subnet_name (optional) - Subnet name if create_vnet is true
- address_prefix (default: 10.0.0.0/16) - VNet address space
- subnet_prefix (default: 10.0.0.0/23) - Subnet address prefix
- registry_server (optional) - Private registry server (e.g., bcaddev.azurecr.io)
- registry_username (optional) - Registry username
- registry_password (optional, sensitive) - Registry password

## Quick start

1. Ensure you are logged into Azure via the Azure CLI with the desired subscription selected.
2. Provide an `environment_name` or use defaults:

```bash
terraform init
terraform plan -var "environment_name=<yourenv>" -out plan.tfplan
terraform apply plan.tfplan
```

You can also use a tfvars file:

```bash
cp example.tfvars .tfvars
# Edit values
terraform plan -var-file=.tfvars -out plan.tfplan
terraform apply plan.tfplan
```

## Outputs

- resource_group_name
- storage_account_name
- file_share_name
- container_group_name
- container_group_fqdn

## Cleanup

```bash
terraform destroy -var "environment_name=<yourenv>"
```

## Notes

- Mirrors the Bicep parameters and defaults as closely as possible.
- Container Group uses public IP; for private, modify accordingly.
