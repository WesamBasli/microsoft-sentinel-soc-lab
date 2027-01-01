resource "azurerm_virtual_machine_extension" "azure_monitor_agent" {
  name                       = "AzureMonitorWindowsAgent"
  virtual_machine_id         = data.azurerm_virtual_machine.endpoint.id
  publisher                  = "Microsoft.Azure.Monitor"
  type                       = "AzureMonitorWindowsAgent"
  type_handler_version       = "1.47"
  auto_upgrade_minor_version = true
  automatic_upgrade_enabled  = true

  tags = azurerm_resource_group.lab.tags

  depends_on = [
    azurerm_monitor_data_collection_rule_association.windows_security,
    azurerm_monitor_data_collection_rule_association.windows_operational
  ]
}