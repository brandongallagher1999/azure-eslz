# Defines root ALZ hierarchy settings, library version, and optional central logging policy defaults.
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

  # Set to a specific Management Group ID or leave null to deploy under Management Group (Tenant Root Group)
  parent_management_group_id = null
  parent_resource_id         = coalesce(local.parent_management_group_id, data.azapi_client_config.current.tenant_id)

  # Leaf management group workspaces create and place their own subscriptions via avm-ptn-alz-sub-vending.
  subscription_placement = {}

  # Optional: populate after deploying Subscription (sub-alz-mgmt-prod-001) to wire Log Analytics Workspace (log-alz-mgmt-prod-cae-001) and Data Collection Rules policy defaults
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
