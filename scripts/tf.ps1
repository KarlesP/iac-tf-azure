# Local terraform runner for deployment roots.
#
# Usage: scripts/tf.ps1 -Deployment key_vault -Env dev [-Action plan|apply|destroy]
#
# State: local by default (backend_override.tf, gitignored). Set TF_STATE_RG,
# TF_SA_NAME and TF_CONTAINER_NAME env vars to use the shared azurerm backend.
param(
    [Parameter(Mandatory)][string]$Deployment,
    [Parameter(Mandatory)][string]$Env,
    [ValidateSet("plan", "apply", "destroy")][string]$Action = "plan"
)

$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $PSScriptRoot
$dir = Join-Path $root "deployments\$Deployment"
$varFile = "env/$Env.tfvars"

if (-not (Test-Path $dir)) { throw "no such deployment: $dir" }
if (-not (Test-Path (Join-Path $dir $varFile))) { throw "no such var file: $dir\$varFile" }

Push-Location $dir
try {
    if ($env:TF_STATE_RG) {
        Remove-Item backend_override.tf -ErrorAction SilentlyContinue
        terraform init -input=false `
            -backend-config="resource_group_name=$($env:TF_STATE_RG)" `
            -backend-config="storage_account_name=$($env:TF_SA_NAME)" `
            -backend-config="container_name=$($env:TF_CONTAINER_NAME)" `
            -backend-config="key=$Deployment.$Env.tfstate"
    }
    else {
        # Override the azurerm backend with local state for standalone runs
        Set-Content backend_override.tf "terraform {`n  backend `"local`" {}`n}"
        terraform init -input=false
    }
    if ($LASTEXITCODE) { throw "terraform init failed" }

    terraform validate
    if ($LASTEXITCODE) { throw "terraform validate failed" }

    terraform $Action -var-file="$varFile"
    exit $LASTEXITCODE
}
finally {
    Pop-Location
}
