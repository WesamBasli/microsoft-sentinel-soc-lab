resource "azurerm_virtual_network" "lab" {
  name                = "vnet-sentinel-lab"
  location            = "westus2"
  resource_group_name = azurerm_resource_group.lab.name
  address_space       = ["10.42.0.0/16"]

  tags = azurerm_resource_group.lab.tags

  lifecycle {
    prevent_destroy = true
  }
}

resource "azurerm_subnet" "workload" {
  name                 = "snet-workload"
  resource_group_name  = azurerm_resource_group.lab.name
  virtual_network_name = azurerm_virtual_network.lab.name
  address_prefixes     = ["10.42.1.0/24"]

  default_outbound_access_enabled               = false
  service_endpoints                             = ["Microsoft.KeyVault"]
  private_endpoint_network_policies             = "Disabled"
  private_link_service_network_policies_enabled = true

  lifecycle {
    prevent_destroy = true
  }
}
