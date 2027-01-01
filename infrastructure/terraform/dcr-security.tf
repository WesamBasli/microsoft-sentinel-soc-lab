resource "azurerm_monitor_data_collection_rule" "windows_security" {
  name                = "dcr-sentinel-windows-security"
  resource_group_name = azurerm_resource_group.lab.name
  location            = azurerm_log_analytics_workspace.lab.location
  kind                = "Windows"

  destinations {
    log_analytics {
      name                  = "lab-workspace"
      workspace_resource_id = azurerm_log_analytics_workspace.lab.id
    }
  }

  data_flow {
    streams      = ["Microsoft-SecurityEvent"]
    destinations = ["lab-workspace"]
  }

  data_sources {
    windows_event_log {
      name    = "windows-security-events"
      streams = ["Microsoft-SecurityEvent"]

      x_path_queries = [
        "Security!*[System[(EventID=4624 or EventID=4625 or EventID=4688 or EventID=4720 or EventID=4726 or EventID=4732 or EventID=4733 or EventID=4719 or EventID=1102)]]"
      ]
    }
  }

  tags = azurerm_resource_group.lab.tags
}
