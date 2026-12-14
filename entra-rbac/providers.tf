provider "azapi" {}

provider "azuread" {}

# AzureRM v4 uses ARM_SUBSCRIPTION_ID from the environment when targeting management group RBAC scopes.
provider "azurerm" {
  features {}
}
