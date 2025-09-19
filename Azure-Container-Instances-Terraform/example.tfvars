environment_name = "qdrantazure"
location         = "eastus"
container_memory_gb = 0.5
container_cpu_core  = 0.25
storage_file_share_name = "aciqdrantshare"
image_name = "mcr.microsoft.com/azuredocs/aci-helloworld:latest"
# image_name = "qdrant/qdrant:v1.15.4"
dns_name_label = "qdrant-aci-dns"
# create_vnet = true  # Uncomment to create VNet for private networking
# vnet_name = "qdrantazure-vnet"
# subnet_name = "aci-subnet"
# address_prefix = "10.0.0.0/16"
# subnet_prefix = "10.0.0.0/23"

subscription_id = "..." # DevTest KK
