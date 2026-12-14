# Configure remote state storage before running `terraform init` in production.
#
# terraform {
#   backend "azurerm" {
#     resource_group_name  = "rg-eslz-tfstate-prod"
#     storage_account_name = "steslztfstateprod"
#     container_name       = "tfstate"
#     key                  = "management-groups-root.tfstate"
#     use_oidc             = true
#   }
# }
