provider "azapi" {
  subscription_id = local.subscription_id
}

provider "azurerm" {
  subscription_id = local.subscription_id

  features {
    resource_group {
      prevent_deletion_if_contains_resources = true
    }
  }
}
