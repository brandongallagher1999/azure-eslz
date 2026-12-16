# Configuration, resource providers, and tags for Subscription (sub-alz-mgmt-prod-001).
locals {
  sub_alz_mgmt_prod_001 = {
    location              = local.default_location
    region_short          = local.default_region_short
    workload              = "alz-mgmt"
    environment           = "prod"
    instance              = "001"
    subscription_workload = "Production"
    enable_sentinel       = false

    resource_providers = {
      "Microsoft.OperationalInsights"  = []
      "Microsoft.OperationsManagement" = []
      "Microsoft.Automation"           = []
      "Microsoft.Insights"             = []
      "Microsoft.ManagedIdentity"      = []
      "Microsoft.SecurityInsights"     = []
    }
  }

  sub_alz_mgmt_prod_001_name = "sub-${local.sub_alz_mgmt_prod_001.workload}-${local.sub_alz_mgmt_prod_001.environment}-${local.sub_alz_mgmt_prod_001.instance}"

  sub_alz_mgmt_prod_001_tags = merge(local.common_tags, {
    Workload    = local.sub_alz_mgmt_prod_001.workload
    Environment = local.sub_alz_mgmt_prod_001.environment
    Region      = local.sub_alz_mgmt_prod_001.location
  })
}

# Resources: None (CAF naming utility)
# Purpose:   Generates CAF-compliant names for Resource Group (rg-alz-mgmt-prod-cae-001), Log Analytics Workspace (log-alz-mgmt-prod-cae-001), and Automation Account (aa-alz-mgmt-prod-cae-001).
module "naming_alz_mgmt_prod_001" {
  source  = "Azure/avm-utl-naming/azure"
  version = "~> 0.3"

  suffix = [
    local.sub_alz_mgmt_prod_001.workload,
    local.sub_alz_mgmt_prod_001.environment,
    local.sub_alz_mgmt_prod_001.region_short,
    local.sub_alz_mgmt_prod_001.instance,
  ]
}

# Resources: Subscription Alias, Management Group Association, Resource Provider Registrations
# Purpose:   Creates Subscription (sub-alz-mgmt-prod-001), places it under Management Group (management), and registers observability providers.
module "sub_alz_mgmt_prod_001" {
  source  = "Azure/avm-ptn-alz-sub-vending/azure"
  version = "~> 0.4"

  location                                          = local.sub_alz_mgmt_prod_001.location
  enable_telemetry                                  = local.enable_telemetry
  subscription_alias_enabled                        = true
  subscription_display_name                         = local.sub_alz_mgmt_prod_001_name
  subscription_alias_name                           = local.sub_alz_mgmt_prod_001_name
  subscription_billing_scope                        = local.billing_scope
  subscription_workload                             = local.sub_alz_mgmt_prod_001.subscription_workload
  subscription_management_group_association_enabled = true
  subscription_management_group_id                  = local.management_group_id
  subscription_tags                                 = local.sub_alz_mgmt_prod_001_tags

  subscription_register_resource_providers_enabled      = true
  subscription_register_resource_providers_and_features = local.sub_alz_mgmt_prod_001.resource_providers
}

# Subscription-scoped AzAPI provider targeting Subscription (sub-alz-mgmt-prod-001).
provider "azapi" {
  alias           = "sub_alz_mgmt_prod_001"
  subscription_id = module.sub_alz_mgmt_prod_001.subscription_id
}

# Subscription-scoped AzureRM provider targeting Subscription (sub-alz-mgmt-prod-001).
provider "azurerm" {
  alias           = "sub_alz_mgmt_prod_001"
  subscription_id = module.sub_alz_mgmt_prod_001.subscription_id

  features {
    resource_group {
      prevent_deletion_if_contains_resources = true
    }
  }
}

# Resources: Resource Group, Log Analytics Workspace, Log Analytics Solutions, Data Collection Rules, User-Assigned Managed Identity
# Purpose:   Deploys Resource Group (rg-alz-mgmt-prod-cae-001), Log Analytics Workspace (log-alz-mgmt-prod-cae-001), and Data Collection Rules into Subscription (sub-alz-mgmt-prod-001).
module "mgmt_alz_mgmt_prod_001" {
  source  = "Azure/avm-ptn-alz-management/azurerm"
  version = "~> 0.10"

  providers = {
    azapi   = azapi.sub_alz_mgmt_prod_001
    azurerm = azurerm.sub_alz_mgmt_prod_001
  }

  location                     = local.sub_alz_mgmt_prod_001.location
  resource_group_name          = module.naming_alz_mgmt_prod_001.names.resource_group.name
  log_analytics_workspace_name = module.naming_alz_mgmt_prod_001.names.log_analytics_workspace.name
  automation_account_name      = module.naming_alz_mgmt_prod_001.names.automation_account.name
  sentinel_onboarding          = local.sub_alz_mgmt_prod_001.enable_sentinel ? {} : null
  enable_telemetry             = local.enable_telemetry
  tags                         = local.sub_alz_mgmt_prod_001_tags

  depends_on = [module.sub_alz_mgmt_prod_001]
}

# Exposes the vended ID for Subscription (sub-alz-mgmt-prod-001).
output "sub_alz_mgmt_prod_001_subscription_id" {
  description = "Subscription ID vended for sub-alz-mgmt-prod-001."
  value       = module.sub_alz_mgmt_prod_001.subscription_id
}

# Exposes the resource ID of Log Analytics Workspace (log-alz-mgmt-prod-cae-001) in Subscription (sub-alz-mgmt-prod-001).
output "sub_alz_mgmt_prod_001_log_analytics_workspace_id" {
  description = "Resource ID of the Log Analytics workspace in sub-alz-mgmt-prod-001."
  value       = module.mgmt_alz_mgmt_prod_001.resource_id
}

# Exposes the resource IDs of the Data Collection Rules in Subscription (sub-alz-mgmt-prod-001).
output "sub_alz_mgmt_prod_001_data_collection_rule_ids" {
  description = "Map of Azure Monitor Agent Data Collection Rule resource IDs in sub-alz-mgmt-prod-001."
  value       = module.mgmt_alz_mgmt_prod_001.data_collection_rule_ids
}

# Exposes the resource IDs of User-Assigned Managed Identities in Subscription (sub-alz-mgmt-prod-001).
output "sub_alz_mgmt_prod_001_user_assigned_identity_ids" {
  description = "Map of user-assigned managed identity resource IDs in sub-alz-mgmt-prod-001."
  value       = module.mgmt_alz_mgmt_prod_001.user_assigned_identity_ids
}
