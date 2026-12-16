# ALZ provider that loads the official Azure Landing Zones library (plus optional custom lib/ overrides).
provider "alz" {
  library_references = concat(
    [
      {
        path = "platform/alz"
        ref  = local.alz_library_ref
      }
    ],
    local.enable_custom_library ? [
      {
        custom_url = "${path.root}/../lib"
      }
    ] : []
  )
}

# AzAPI provider used by the ALZ pattern module to deploy management groups and policies.
provider "azapi" {}

# AzureRM provider used for ARM compatibility within the ALZ root workspace.
provider "azurerm" {
  features {}
}
