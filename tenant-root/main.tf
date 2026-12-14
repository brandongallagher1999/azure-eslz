data "azapi_client_config" "current" {}

locals {
  location         = "canadaeast"
  region_short     = "cae"
  workload         = "alz"
  environment      = "prod"
  instance         = "001"
  enable_telemetry = true

  alz_library_ref       = "2026.01.3"
  enable_custom_library = false
  architecture_name     = "alz"

  tags = {
    ManagementGroup = "root"
    Workload        = local.workload
    Environment     = local.environment
    Region          = local.location
    ManagedBy       = "Terraform"
    Framework       = "Azure-Verified-Modules"
  }

  # Set to a specific management group ID or leave null to deploy under the Tenant Root Group
  parent_management_group_id = null
  parent_resource_id         = coalesce(local.parent_management_group_id, data.azapi_client_config.current.tenant_id)

  # Place existing platform subscriptions (management, connectivity) into their ALZ management groups
  subscription_placement = {
    # management = {
    #   subscription_id       = "00000000-0000-0000-0000-000000000001"
    #   management_group_name = "management"
    # }
    # connectivity = {
    #   subscription_id       = "00000000-0000-0000-0000-000000000002"
    #   management_group_name = "connectivity"
    # }
  }

  # Optional: populate after deploying management-groups/platform/management to wire AMA/Log Analytics policy defaults
  log_analytics_workspace_id = null
  data_collection_rule_ids = {
    change_tracking = null
    defender_sql    = null
    vm_insights     = null
  }

  policy_default_values = merge(
    local.log_analytics_workspace_id != null ? {
      log_analytics_workspace_id = jsonencode({
        value = local.log_analytics_workspace_id
      })
    } : {},
    local.data_collection_rule_ids.change_tracking != null ? {
      ama_change_tracking_data_collection_rule_id = jsonencode({
        value = local.data_collection_rule_ids.change_tracking
      })
    } : {},
    local.data_collection_rule_ids.defender_sql != null ? {
      ama_mdfc_sql_data_collection_rule_id = jsonencode({
        value = local.data_collection_rule_ids.defender_sql
      })
    } : {},
    local.data_collection_rule_ids.vm_insights != null ? {
      ama_vm_insights_data_collection_rule_id = jsonencode({
        value = local.data_collection_rule_ids.vm_insights
      })
    } : {},
  )
}

# Deploys the ALZ Management Group hierarchy, policy definitions/assignments, and custom RBAC roles.
module "alz" {
  source  = "Azure/avm-ptn-alz/azurerm"
  version = "~> 0.24"

  architecture_name      = local.architecture_name
  location               = local.location
  parent_resource_id     = local.parent_resource_id
  subscription_placement = local.subscription_placement
  policy_default_values  = local.policy_default_values
  enable_telemetry       = local.enable_telemetry
}
