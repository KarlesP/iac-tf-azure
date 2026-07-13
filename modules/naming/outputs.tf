output "names" {
  description = "CAF-compliant name per resource type, e.g. names.key_vault = kv-<workload>-<env>-<region>-<instance>"
  value       = local.names
}

output "suffix" {
  description = "The shared name suffix (workload-environment-region-instance) for resource types not in the map"
  value       = local.suffix
}

output "region_short" {
  description = "Shortened region code used in names"
  value       = local.region
}
