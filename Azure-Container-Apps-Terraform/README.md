# Azure Container Apps - Terraform

This folder provides a Terraform equivalent of the Bicep deployment in `Azure-Container-Apps/` to deploy Qdrant on Azure Container Apps with Azure Files persistent storage.

## What it creates

- Resource Group: `<environment_name>-rg`
- Virtual Network and subnet for Container Apps Environment infra
- Storage Account (Premium FileStorage) and Azure Files share
- Container Apps Managed Environment attached to the infra subnet
- Environment Storage (Azure Files) for the environment
- Two Container Apps running `qdrant/qdrant`:
  - HTTP app exposed on port 6333
  - gRPC app exposed on TCP port 6334 (exposedPort 6334)
  - Both mount the same Azure Files share at `/qdrant/storage`

## Variables

Key variables (see `variables.tf`):

- environment_name (required)
- resource_group_name (optional; defaults to `<environment_name>-rg`)
- location (default: eastus)
- address_prefix (default: 10.0.0.0/16)
- subnet_prefix (default: 10.0.0.0/23)
- storage_sku (default: Premium_LRS)
- storage_name (optional; defaults to environment_name, must be unique & lowercase)
- share_name (optional; defaults to `${environment_name}qdrantazfiles`)
- http_cpu/http_memory, grpc_cpu/grpc_memory

## Quick start

1. Ensure you are logged into Azure via the Azure CLI with the desired subscription selected.
2. Provide an `environment_name` (3-24 lowercase letters and digits recommended if used as the storage account name):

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
- container_apps_environment_name
- qdrant_http_fqdn
- qdrant_grpc_fqdn
- storage_account_name
- file_share_name

## Cleanup

```bash
terraform destroy -var "environment_name=<yourenv>"
```

## Notes

- Storage account names must be globally unique, lowercase, and 3-24 characters.
- This mirrors the Bicep parameters and defaults as closely as possible.
- No Log Analytics workspace is explicitly configured; Azure may still collect basic diagnostics.
