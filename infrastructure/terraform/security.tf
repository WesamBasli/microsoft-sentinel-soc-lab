resource "azurerm_network_security_group" "lab" {
  name                = "nsg-sentinel-lab"
  location            = "westus2"
  resource_group_name = azurerm_resource_group.lab.name

  tags = azurerm_resource_group.lab.tags

  lifecycle {
    prevent_destroy = true
  }
}

resource "azurerm_network_security_rule" "deny_internet_inbound" {
  name                        = "Deny-Internet-Inbound"
  description                 = "Block unsolicited inbound internet traffic to lab workloads."
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Deny"
  protocol                    = "*"
  source_port_range           = "*"
  destination_port_range      = "*"
  source_address_prefix       = "Internet"
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.lab.name
  network_security_group_name = azurerm_network_security_group.lab.name

  lifecycle {
    prevent_destroy = true
  }
}

resource "azurerm_subnet_network_security_group_association" "workload" {
  subnet_id                 = azurerm_subnet.workload.id
  network_security_group_id = azurerm_network_security_group.lab.id

  depends_on = [
    azurerm_network_security_rule.deny_internet_inbound
  ]

  lifecycle {
    prevent_destroy = true
  }
}
