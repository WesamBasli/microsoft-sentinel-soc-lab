resource "azurerm_key_vault" "lab" {
  name                = var.key_vault_name
  location            = "westus2"
  resource_group_name = azurerm_resource_group.lab.name
  tenant_id           = var.tenant_id
  sku_name            = "standard"

  rbac_authorization_enabled = true

  soft_delete_retention_days = 7
  purge_protection_enabled   = false

  public_network_access_enabled = true

  network_acls {
    bypass                     = "None"
    default_action             = "Deny"
    virtual_network_subnet_ids = [azurerm_subnet.workload.id]
  }

  tags = azurerm_resource_group.lab.tags

  lifecycle {
    prevent_destroy = true
  }
}
