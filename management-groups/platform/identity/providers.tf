provider "azapi" {}

# AzureRM v4 uses ARM_SUBSCRIPTION_ID from the environment when not set explicitly.
# Network resources below target the vended subscription via azapi `parent_id` from the subscription module.
provider "azurerm" {
  features {}
}
