provider "azurerm" {
  features {}

  subscription_id = var.subscription_id
  tenant_id       = var.tenant_id
  use_cli         = true

  resource_provider_registrations = "none"
}
