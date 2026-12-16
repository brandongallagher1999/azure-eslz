# AzAPI provider for ARM operations that target resource IDs directly.
provider "azapi" {}

# AzureAD provider for creating and managing Entra ID security groups.
provider "azuread" {}

# AzureRM v4 provider for management-group RBAC assignments (uses ARM_SUBSCRIPTION_ID from environment).
provider "azurerm" {
  features {}
}
