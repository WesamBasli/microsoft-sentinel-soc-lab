resource "azurerm_sentinel_log_analytics_workspace_onboarding" "lab" {
  workspace_id                 = azurerm_log_analytics_workspace.lab.id
  customer_managed_key_enabled = false

  lifecycle {
    prevent_destroy = true
  }
}
