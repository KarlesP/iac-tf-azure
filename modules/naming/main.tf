# CAF-compliant resource names, generated instead of validated:
# https://learn.microsoft.com/en-us/azure/cloud-adoption-framework/ready/azure-best-practices/resource-naming
#
# Pattern: <abbr>-<workload>-<environment>-<region>-<instance>
# Compact resources (storage, ACR) drop the hyphens per their naming rules.
#
# The scheme lives in naming.json — the same file workflows read with jq —
# so Terraform and CI can never disagree about a name.

locals {
  scheme = jsondecode(file("${path.module}/naming.json"))

  region = lookup(local.scheme.regions, lower(var.location), lower(var.location))
  suffix = "${var.workload}-${var.environment}-${local.region}-${var.instance}"

  names = merge(
    { for type, abbr in local.scheme.abbreviations : type => "${abbr}-${local.suffix}" },
    { for type, abbr in local.scheme.compact_abbreviations : type => "${abbr}${var.workload}${var.environment}${local.region}${var.instance}" },
  )
}
