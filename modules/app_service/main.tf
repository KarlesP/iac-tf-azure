resource "azurerm_application_insights" "this" {
  count = var.enable_application_insights ? 1 : 0

  name                = coalesce(var.application_insights_name, "${var.name}-appi")
  location            = var.location
  resource_group_name = var.resource_group_name
  application_type    = "web"

  tags = var.tags
}

resource "azurerm_service_plan" "this" {
  name                = var.service_plan_name
  location            = var.location
  resource_group_name = var.resource_group_name
  sku_name            = var.service_plan_sku_name
  os_type             = "Windows"

  tags = var.tags
}

resource "azurerm_windows_web_app" "this" {
  name                            = var.name
  location                        = var.location
  resource_group_name             = var.resource_group_name
  service_plan_id                 = azurerm_service_plan.this.id
  key_vault_reference_identity_id = var.key_vault_reference_identity_id
  public_network_access_enabled   = var.public_network_access_enabled
  https_only                      = var.https_only

  site_config {
    http2_enabled       = var.http2_enabled
    websockets_enabled  = var.websockets_enabled
    always_on           = var.always_on
    minimum_tls_version = var.min_tls_version

    application_stack {
      current_stack  = "dotnet"
      dotnet_version = var.dotnet_version
    }
  }

  dynamic "logs" {
    for_each = var.blob_log_sas_url == null ? [] : [1]
    content {
      application_logs {
        file_system_level = "Information"
        azure_blob_storage {
          level             = "Error"
          sas_url           = var.blob_log_sas_url
          retention_in_days = var.log_retention_in_days
        }
      }
    }
  }

  app_settings = merge(
    var.app_settings,
    var.enable_application_insights ? {
      "APPLICATIONINSIGHTS_CONNECTION_STRING" = azurerm_application_insights.this[0].connection_string
    } : {}
  )

  identity {
    type         = var.identity_type
    identity_ids = var.identity_ids
  }

  tags = var.tags
}
