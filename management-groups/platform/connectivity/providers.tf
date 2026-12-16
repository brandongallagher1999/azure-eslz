# Default AzAPI provider used by subscription-vending modules to create subscriptions at tenant/billing scope.
provider "azapi" {}

# Default AzureRM provider; subscription-scoped aliases in each sub-*.tf target the newly vended subscriptions.
provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = true
    }
  }
}
