# Reads Virtual Network (vnet-alz-conn-prod-cae-001) resource ID produced by the connectivity workspace.
# Switch `backend` to "azurerm" when remote state is enabled in backend.tf.
data "terraform_remote_state" "connectivity" {
  backend = "local"

  config = {
    path = "../../platform/connectivity/terraform.tfstate"
  }
}
