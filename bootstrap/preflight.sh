#!/usr/bin/env bash
# Client readiness checklist: verifies tooling, the app's access level
# (Contributor expected) and surfaces any Azure Policy assignments that
# govern the subscription.
#
# Usage:
#   bootstrap/preflight.sh [<client-id>]
#     <client-id>  app registration to check (default: AZURE_CLIENT_ID env,
#                  else the identity you are logged in as)
set -uo pipefail

client_id=${1:-${AZURE_CLIENT_ID:-}}
pass=0; fail=0

ok()   { echo "✅ $1"; pass=$((pass+1)); }
bad()  { echo "❌ $1"; fail=$((fail+1)); }
info() { echo "ℹ️  $1"; }

echo "== Preflight checklist =="

# --- tooling -----------------------------------------------------------------
command -v az >/dev/null 2>&1 || command -v az.cmd >/dev/null 2>&1 \
  && ok "Azure CLI installed" || bad "Azure CLI missing — https://aka.ms/azure-cli"
command -v terraform >/dev/null 2>&1 \
  && ok "Terraform installed ($(terraform version | head -1))" \
  || bad "Terraform missing — https://developer.hashicorp.com/terraform/install"

# --- login -------------------------------------------------------------------
account=$(az account show -o json 2>/dev/null)
if [ -n "$account" ]; then
  sub_id=$(echo "$account" | grep -o '"id": *"[^"]*"' | head -1 | cut -d'"' -f4)
  sub_name=$(echo "$account" | grep -o '"name": *"[^"]*"' | head -1 | cut -d'"' -f4)
  ok "Logged in to Azure — subscription: $sub_name"
else
  bad "Not logged in — run: az login"
  echo; echo "Fix the ❌ items above and re-run."; exit 1
fi

# --- access level ------------------------------------------------------------
if [ -n "$client_id" ]; then
  roles=$(az role assignment list --assignee "$client_id" --all \
    --query "[?contains(scope, '$sub_id')].roleDefinitionName" -o tsv 2>/dev/null | sort -u)
  if echo "$roles" | grep -qx "Contributor"; then
    ok "App $client_id has Contributor on this subscription"
  elif echo "$roles" | grep -qx "Owner"; then
    info "App $client_id has Owner — more than needed; Contributor is enough"
    pass=$((pass+1))
  elif [ -n "$roles" ]; then
    bad "App $client_id has [$(echo $roles | tr '\n' ' ')] but not Contributor — grant it: az role assignment create --assignee $client_id --role Contributor --scope /subscriptions/$sub_id"
  else
    bad "App $client_id has no role on this subscription — grant Contributor (or run the bootstrap)"
  fi
else
  info "No client-id given — skipping app access check (pass one: preflight.sh <client-id>)"
fi

# --- landing zone policies ---------------------------------------------------
policy_count=$(az policy assignment list --disable-scope-strict-match --query "length(@)" -o tsv 2>/dev/null || echo "?")
if [ "$policy_count" = "?" ]; then
  info "Could not list policy assignments (needs Reader on the subscription)"
elif [ "$policy_count" -gt 0 ]; then
  info "There are $policy_count policy assignment(s) applied to your infrastructure."
  info "Please be sure the next steps are allowed by your policy — the deploy"
  info "workflow's policy pre-flight will list any Deny conflicts before applying."
  az policy assignment list --disable-scope-strict-match \
    --query "[].{name:displayName || name, enforcement:enforcementMode}" -o table 2>/dev/null | head -15
else
  ok "No policy assignments on this subscription"
fi

# --- summary -----------------------------------------------------------------
echo
echo "== $pass passed, $fail to fix =="
[ "$fail" -eq 0 ] && echo "You are ready: set the repo secrets/variables (bootstrap output) and deploy."
exit "$fail"
