resource "azurerm_resource_group" "lab" {
  name     = "rg-sentinel-lab"
  location = "eastus"

  tags = {
    Project     = "Microsoft-Sentinel-Lab"
    Environment = "Lab"
    Purpose     = "Cybersecurity-Training"
  }

  lifecycle {
    prevent_destroy = true
  }
}
