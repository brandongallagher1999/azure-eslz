# Reads the current tenant context so the ALZ hierarchy anchors under Management Group (Tenant Root Group).
data "azapi_client_config" "current" {}

# Resources: Management Groups, Policy Definitions, Policy Set Definitions, Policy Assignments, Custom Role Definitions
# Purpose:   Deploys the Management Group hierarchy (platform, landing-zones, sandbox, decommissioned), baseline policies, and custom RBAC roles.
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

# Exposes the resource IDs of all created Management Groups (platform, management, connectivity, identity, landing-zones, corp, online, sandbox, decommissioned).
output "management_group_resource_ids" {
  description = "Map of ALZ management group resource IDs created by avm-ptn-alz."
  value       = module.alz.management_group_resource_ids
}
