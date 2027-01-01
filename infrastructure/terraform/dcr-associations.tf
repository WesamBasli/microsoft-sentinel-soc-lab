resource "azurerm_monitor_data_collection_rule_association" "windows_security" {
  name                    = "dcra-sentinel-windows-security"
  target_resource_id      = data.azurerm_virtual_machine.endpoint.id
  data_collection_rule_id = azurerm_monitor_data_collection_rule.windows_security.id
  description             = "Associate targeted Windows Security Events collection with the lab endpoint."
}

resource "azurerm_monitor_data_collection_rule_association" "windows_operational" {
  name                    = "dcra-sentinel-windows-operational"
  target_resource_id      = data.azurerm_virtual_machine.endpoint.id
  data_collection_rule_id = azurerm_monitor_data_collection_rule.windows_operational.id
  description             = "Associate Sysmon and PowerShell operational event collection with the lab endpoint."
}
