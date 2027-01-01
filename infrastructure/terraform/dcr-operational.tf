resource "azurerm_monitor_data_collection_rule" "windows_operational" {
  name                = "dcr-sentinel-windows-operational"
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
    streams      = ["Microsoft-Event"]
    destinations = ["lab-workspace"]
  }

  data_sources {
    windows_event_log {
      name    = "windows-operational-events"
      streams = ["Microsoft-Event"]

      x_path_queries = [
        "Microsoft-Windows-Sysmon/Operational!*[System[(EventID=1 or EventID=3 or EventID=11 or EventID=12 or EventID=13 or EventID=22)]]",
        "Microsoft-Windows-PowerShell/Operational!*[System[(EventID=4103 or EventID=4104)]]"
      ]
    }
  }

  tags = azurerm_resource_group.lab.tags
}
