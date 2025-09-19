#!/bin/bash

az container create \
  --resource-group rgqdrantazure \
  --name aci-qdrant-dev \
  --os-type Linux \
  --image mcr.microsoft.com/azuredocs/aci-helloworld:latest \
  --cpu 1 \
  --memory 4 \
  --ports 80 6333 6334 \
  --dns-name-label qdrant-aci-dns \
  --debug
