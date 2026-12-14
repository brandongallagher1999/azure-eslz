# Configure remote state storage before running `terraform init` in production.
#
# terraform {
#   backend "azurerm" {
#     resource_group_name  = "rg-eslz-tfstate-prod-cae-001"
#     storage_account_name = "steslztfstateprodcae001"
#     container_name       = "tfstate"
#     key                  = "entra-rbac.tfstate"
#     use_oidc             = true
#   }
# }
