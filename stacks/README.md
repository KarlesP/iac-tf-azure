# Stacks

Workload compositions migrated as-is from their pre-monorepo branches — **not** refactored to the module standard yet. Each declares its own resources instead of consuming `modules/`; rework them into module-based deployments (or move them to the landing-zone repo) before reuse.

| Stack | Contents |
|---|---|
| `private_function` | Private Function App: VNet, private endpoints/DNS, KV, optional jumpbox/bastion/NAT |
| `self_hosted_runners` | GitHub self-hosted runner VM via cloud-init |
