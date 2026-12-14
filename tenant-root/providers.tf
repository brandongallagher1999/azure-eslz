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

provider "azapi" {}

provider "azurerm" {
  features {}
}
