# Client readiness checklist: verifies tooling, the app's access level
# (Contributor expected) and surfaces any Azure Policy assignments that
# govern the subscription.
#
# Usage: bootstrap/preflight.ps1 [-ClientId <app-client-id>]
param(
    [string]$ClientId = $env:AZURE_CLIENT_ID
)

$pass = 0; $fail = 0
function Ok($m)   { Write-Host "✅ $m"; $script:pass++ }
function Bad($m)  { Write-Host "❌ $m"; $script:fail++ }
function Info($m) { Write-Host "ℹ️  $m" }

Write-Host "== Preflight checklist =="

# --- tooling -----------------------------------------------------------------
if (Get-Command az -ErrorAction SilentlyContinue) { Ok "Azure CLI installed" }
else { Bad "Azure CLI missing — https://aka.ms/azure-cli" }
if (Get-Command terraform -ErrorAction SilentlyContinue) { Ok "Terraform installed ($(terraform version | Select-Object -First 1))" }
else { Bad "Terraform missing — https://developer.hashicorp.com/terraform/install" }

# --- login -------------------------------------------------------------------
$account = az account show -o json 2>$null | ConvertFrom-Json
if ($account) {
    Ok "Logged in to Azure — subscription: $($account.name)"
    $subId = $account.id
}
else {
    Bad "Not logged in — run: az login"
    Write-Host "`nFix the ❌ items above and re-run."
    exit 1
}

# --- access level ------------------------------------------------------------
if ($ClientId) {
    $roles = az role assignment list --assignee $ClientId --all `
        --query "[?contains(scope, '$subId')].roleDefinitionName" -o tsv 2>$null | Sort-Object -Unique
    if ($roles -contains "Contributor") { Ok "App $ClientId has Contributor on this subscription" }
    elseif ($roles -contains "Owner") { Info "App $ClientId has Owner — more than needed; Contributor is enough"; $pass++ }
    elseif ($roles) { Bad "App $ClientId has [$($roles -join ', ')] but not Contributor — grant it: az role assignment create --assignee $ClientId --role Contributor --scope /subscriptions/$subId" }
    else { Bad "App $ClientId has no role on this subscription — grant Contributor (or run the bootstrap)" }
}
else {
    Info "No client-id given — skipping app access check (pass one: preflight.ps1 -ClientId <id>)"
}

# --- landing zone policies ---------------------------------------------------
$assignments = az policy assignment list --disable-scope-strict-match -o json 2>$null | ConvertFrom-Json
if ($null -eq $assignments) {
    Info "Could not list policy assignments (needs Reader on the subscription)"
}
elseif ($assignments.Count -gt 0) {
    Info "There are $($assignments.Count) policy assignment(s) applied to your infrastructure."
    Info "Please be sure the next steps are allowed by your policy — the deploy"
    Info "workflow's policy pre-flight will list any Deny conflicts before applying."
    $assignments | Select-Object -First 15 |
        ForEach-Object { Write-Host ("   - {0} (enforcement: {1})" -f ($_.displayName ?? $_.name), ($_.enforcementMode ?? "Default")) }
}
else {
    Ok "No policy assignments on this subscription"
}

# --- summary -----------------------------------------------------------------
Write-Host "`n== $pass passed, $fail to fix =="
if ($fail -eq 0) { Write-Host "You are ready: set the repo secrets/variables (bootstrap output) and deploy." }
exit $fail
