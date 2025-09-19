#!/usr/bin/env bash
set -euo pipefail

# Simple helper to init/plan/apply this Terraform configuration.
# Usage:
#   ./deploy.sh <env-name> [location]
# or set TF_VAR_environment_name and TF_VAR_location

ENV_NAME=${1:-${TF_VAR_environment_name:-}}
LOCATION_IN=${2:-${TF_VAR_location:-}}

if [[ -z "$ENV_NAME" ]]; then
  echo "Usage: $0 <environment-name> [location]"
  exit 1
fi

export TF_VAR_environment_name="$ENV_NAME"
if [[ -n "$LOCATION_IN" ]]; then
  export TF_VAR_location="$LOCATION_IN"
fi

# Initialize
terraform init

# Create a plan
terraform plan -out plan.tfplan

# Apply the plan
terraform apply -auto-approve plan.tfplan

# Show outputs
terraform output
