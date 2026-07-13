locals {
  is_windows      = var.os_type == "Windows"
  service_plan_id = var.service_plan_id != null ? var.service_plan_id : azurerm_service_plan.this[0].id

  app_settings = merge(
    var.app_settings,
    var.enable_application_insights ? {
      "APPLICATIONINSIGHTS_CONNECTION_STRING" = azurerm_application_insights.this[0].connection_string
    } : {}
  )
}

resource "azurerm_application_insights" "this" {
  count = var.enable_application_insights ? 1 : 0

  name                = coalesce(var.application_insights_name, "${var.name}-appi")
  location            = var.location
  resource_group_name = var.resource_group_name
  application_type    = "web"

  tags = var.tags
}

# Created only when no existing plan is passed in
resource "azurerm_service_plan" "this" {
  count = var.service_plan_id == null ? 1 : 0

  name                = coalesce(var.service_plan_name, "${var.name}-asp")
  location            = var.location
  resource_group_name = var.resource_group_name
  os_type             = var.os_type
  sku_name            = var.sku_name

  tags = var.tags
}

resource "azurerm_windows_function_app" "this" {
  count = local.is_windows ? 1 : 0

  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  service_plan_id     = local.service_plan_id

  storage_account_name          = var.storage_account_name
  storage_uses_managed_identity = var.storage_uses_managed_identity
  public_network_access_enabled = var.public_network_access_enabled
  https_only                    = var.https_only

  site_config {
    use_32_bit_worker       = var.use_32_bit_worker
    http2_enabled           = var.http2_enabled
    websockets_enabled      = var.websockets_enabled
    minimum_tls_version     = var.min_tls_version
    scm_minimum_tls_version = var.min_tls_version

    application_stack {
      dotnet_version = var.runtime.dotnet_version
    }
  }

  app_settings = local.app_settings

  identity {
    type         = var.identity_type
    identity_ids = var.identity_ids
  }

  tags = var.tags
}

resource "azurerm_linux_function_app" "this" {
  count = local.is_windows ? 0 : 1

  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  service_plan_id     = local.service_plan_id

  storage_account_name          = var.storage_account_name
  storage_uses_managed_identity = var.storage_uses_managed_identity
  public_network_access_enabled = var.public_network_access_enabled
  https_only                    = var.https_only

  site_config {
    http2_enabled           = var.http2_enabled
    websockets_enabled      = var.websockets_enabled
    minimum_tls_version     = var.min_tls_version
    scm_minimum_tls_version = var.min_tls_version

    application_stack {
      dotnet_version     = var.runtime.dotnet_version
      node_version       = var.runtime.node_version
      python_version     = var.runtime.python_version
      java_version       = var.runtime.java_version
      use_custom_runtime = var.runtime.use_custom_runtime
    }
  }

  app_settings = local.app_settings

  identity {
    type         = var.identity_type
    identity_ids = var.identity_ids
  }

  tags = var.tags
}
