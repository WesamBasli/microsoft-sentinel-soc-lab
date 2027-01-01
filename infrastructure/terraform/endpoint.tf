data "azurerm_virtual_machine" "endpoint" {
  name                = "vm-sentinel-win01"
  resource_group_name = azurerm_resource_group.lab.name
}
