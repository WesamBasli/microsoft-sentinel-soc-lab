resource "azurerm_log_analytics_workspace" "lab" {
  name                = "law-sentinel-lab"
  location            = "westus2"
  resource_group_name = azurerm_resource_group.lab.name

  sku               = "PerGB2018"
  retention_in_days = 30
  daily_quota_gb    = 0.1

  local_authentication_enabled    = false
  allow_resource_only_permissions = false

  internet_ingestion_enabled = true
  internet_query_enabled     = true

  tags = azurerm_resource_group.lab.tags

  lifecycle {
    prevent_destroy = true
  }
}
