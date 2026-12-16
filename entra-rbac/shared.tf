# Reads the current Entra ID Tenant ID for Management Group (Tenant Root Group) RBAC scoping.
data "azuread_client_config" "current" {}

# Creates Entra ID Security Groups (grp-eslz-platform-admins-prod, grp-eslz-network-admins-prod, grp-eslz-security-readers-prod, grp-eslz-corp-contributors-prod).
resource "azuread_group" "this" {
  for_each = local.entra_groups

  display_name     = each.value.display_name
  description      = each.value.description
  security_enabled = true
}

# Resources: Role Assignments (Management Group scopes)
# Purpose:   Binds Entra ID Security Groups (grp-eslz-*) to Azure RBAC roles on Management Groups (platform, connectivity, Tenant Root Group, corp).
module "role_assignments" {
  source  = "Azure/avm-res-authorization-roleassignment/azurerm"
  version = "~> 0.3"

  enable_telemetry = local.enable_telemetry

  role_assignments_azure_resource_manager = {
    for key, assignment in local.management_group_rbac : key => {
      principal_id         = azuread_group.this[assignment.group_key].object_id
      principal_type       = "Group"
      role_definition_name = assignment.role_definition_name
      scope                = "/providers/Microsoft.Management/managementGroups/${assignment.management_group_id}"
      description          = assignment.description
    }
  }
}

# Exposes object IDs of the created Entra ID Security Groups (grp-eslz-*).
output "entra_group_object_ids" {
  description = "Map of Entra ID security group keys to object IDs."
  value = {
    for key, group in azuread_group.this : key => group.object_id
  }
}

# Exposes display names of the created Entra ID Security Groups (grp-eslz-*).
output "entra_group_display_names" {
  description = "Map of Entra ID security group keys to display names."
  value = {
    for key, group in azuread_group.this : key => group.display_name
  }
}

# Exposes Role Assignments created across Management Groups (platform, connectivity, Tenant Root Group, corp).
output "role_assignments" {
  description = "Azure Resource Manager role assignments created by avm-res-authorization-roleassignment."
  value       = module.role_assignments.role_assignments
}
