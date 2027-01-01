resource "azurerm_monitor_diagnostic_setting" "activity_log" {
  name                       = "diag-sentinel-activity"
  target_resource_id         = "/subscriptions/${var.subscription_id}"
  log_analytics_workspace_id = azurerm_log_analytics_workspace.lab.id

  enabled_log {
    category = "Administrative"
  }
}
