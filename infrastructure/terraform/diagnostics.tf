resource "azurerm_monitor_diagnostic_setting" "key_vault" {
  name                           = "diag-keyvault-audit"
  target_resource_id             = azurerm_key_vault.lab.id
  log_analytics_workspace_id     = azurerm_log_analytics_workspace.lab.id
  log_analytics_destination_type = "Dedicated"

  enabled_log {
    category = "AuditEvent"
  }
}
