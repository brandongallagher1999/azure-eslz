# Configure remote state before running `terraform init` in production.
# Uncomment exactly ONE backend option below (Azure Storage Account or HCP Terraform / Terraform Cloud).
#
# Option 1: Azure Storage Account backend (`azurerm`)
#
# terraform {
#   backend "azurerm" {
#     resource_group_name  = "rg-eslz-tfstate-prod-cae-001"
#     storage_account_name = "steslztfstateprodcae001"
#     container_name       = "tfstate"
#     key                  = "platform-connectivity.tfstate"
#     use_oidc             = true
#   }
# }
#
# Option 2: HCP Terraform / Terraform Cloud workspace (`cloud`)
#
# terraform {
#   cloud {
#     organization = "your-tfc-organization"
#
#     workspaces {
#       name = "eslz-platform-connectivity"
#     }
#   }
# }
