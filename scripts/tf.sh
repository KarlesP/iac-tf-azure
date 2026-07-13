#!/usr/bin/env bash
# Local terraform runner for deployment roots.
#
# Usage: scripts/tf.sh <deployment> <env> [plan|apply|destroy]
#   scripts/tf.sh key_vault dev plan
#
# State: local by default (backend_override.tf, gitignored). Set TF_STATE_RG,
# TF_SA_NAME and TF_CONTAINER_NAME to use the shared azurerm backend instead.
set -euo pipefail

deployment=${1:?usage: tf.sh <deployment> <env> [plan|apply|destroy]}
env_name=${2:?usage: tf.sh <deployment> <env> [plan|apply|destroy]}
action=${3:-plan}

root="$(cd "$(dirname "$0")/.." && pwd)"
dir="$root/deployments/$deployment"
var_file="env/$env_name.tfvars"

[ -d "$dir" ] || { echo "no such deployment: $dir" >&2; exit 1; }
[ -f "$dir/$var_file" ] || { echo "no such var file: $dir/$var_file" >&2; exit 1; }
case "$action" in plan|apply|destroy) ;; *) echo "action must be plan|apply|destroy" >&2; exit 1;; esac

cd "$dir"

if [ -n "${TF_STATE_RG:-}" ]; then
  rm -f backend_override.tf
  terraform init -input=false \
    -backend-config="resource_group_name=$TF_STATE_RG" \
    -backend-config="storage_account_name=$TF_SA_NAME" \
    -backend-config="container_name=$TF_CONTAINER_NAME" \
    -backend-config="key=$deployment.$env_name.tfstate"
else
  # Override the azurerm backend with local state for standalone runs
  printf 'terraform {\n  backend "local" {}\n}\n' > backend_override.tf
  terraform init -input=false
fi

terraform validate

case "$action" in
  plan)    terraform plan -var-file="$var_file" ;;
  apply)   terraform apply -var-file="$var_file" ;;
  destroy) terraform destroy -var-file="$var_file" ;;
esac
