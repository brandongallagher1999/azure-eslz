provider "azapi" {}

# AzureRM v4 uses ARM_SUBSCRIPTION_ID from the environment when not set explicitly.
# Network resources below target vended subscriptions via azapi `parent_id` from each subscription module.
provider "azurerm" {
  features {}
}
