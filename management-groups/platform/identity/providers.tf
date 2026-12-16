# Default AzAPI provider used for subscription vending and direct parent_id-scoped resource deployments.
provider "azapi" {}

# Default AzureRM provider; add a subscription-aliased provider in sub-*.tf if adding azurerm-backed modules.
provider "azurerm" {
  features {}
}
