# Client onboarding

Deploy from your own fork/clone, with your own service principal, state in
your own subscription. The bootstrap is **optional** — if your platform team
already provides an OIDC-federated app registration and a state storage
account, skip to step 3.

## 1. Preflight — see your checkmarks

```bash
az login                       # an ADMIN identity for the bootstrap step
bootstrap/preflight.sh         # or bootstrap/preflight.ps1
```

Sample output:

```
== Preflight checklist ==
✅ Azure CLI installed
✅ Terraform installed (Terraform v1.9.x)
✅ Logged in to Azure — subscription: CONTOSO-PROD
ℹ️  No client-id given — skipping app access check
ℹ️  There are 12 policy assignment(s) applied to your infrastructure.
ℹ️  Please be sure the next steps are allowed by your policy — the deploy
ℹ️  workflow's policy pre-flight will list any Deny conflicts before applying.
== 3 passed, 0 to fix ==
```

Every ❌ tells you the exact command that fixes it.

## 2. Bootstrap (optional, once)

Creates the app registration (OIDC-federated to *your* repo — no client
secret), grants it Contributor, and builds hardened state storage
(versioning + 14-day soft delete):

```bash
cd bootstrap
terraform init
terraform apply \
  -var github_repository="<your-org>/<your-fork>" \
  -var state_storage_account_name="<globally-unique-name>"
```

Local state on purpose — there is no remote backend before this exists.
Keep `terraform.tfstate` somewhere safe (it contains no secrets).

## 3. Wire the repo

Paste the `github_setup_commands` output from the apply (3 secrets + 4
variables), then create the GitHub environments under
**Settings → Environments** (`dev`, `prod`; required reviewers on `prod`).

## 4. Verify the app — checkmarks again

```bash
bootstrap/preflight.sh <client_id-from-bootstrap-output>
```

Expect: `✅ App ... has Contributor on this subscription`.

## 5. Deploy

- **Actions → E2E deploy with policy pre-flight** — `plan` first. The
  pre-flight lists any policy Deny conflicts in plain language before
  anything is created; apply-time policy rejections are parsed the same way.
- **Actions → Deploy module** — plan/apply/destroy with environment approval.
- Locally: `scripts/tf.sh <deployment> <env> plan` (state stays local unless
  `TF_STATE_RG`/`TF_SA_NAME`/`TF_CONTAINER_NAME` point at your backend).
