# Azure Resource Inventory report per subscription.
# Defaults to every subscription visible in the current Az context;
# pass -TenantId/-SubscriptionIds to scope (replaces the old hardcoded list).
param(
    [string]$TenantId,
    [string[]]$SubscriptionIds,
    [string]$ReportDir = "./ari-reports",
    [switch]$IncludeCosts
)

if (-not $TenantId) { $TenantId = (Get-AzContext).Tenant.Id }
if (-not $SubscriptionIds) { $SubscriptionIds = (Get-AzSubscription -TenantId $TenantId).Id }

foreach ($sub in $SubscriptionIds) {
    $name = (Get-AzSubscription -SubscriptionId $sub).Name -replace '\s+', '_'
    Write-Host "Processing subscription: $name ($sub)"
    Invoke-ARI -TenantID $TenantId -SubscriptionID $sub `
        -ReportDir (Join-Path $ReportDir $name) `
        -IncludeCosts:$IncludeCosts
}
