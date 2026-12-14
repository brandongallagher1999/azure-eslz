data "azuread_client_config" "current" {}

locals {
  location         = "canadaeast"
  region_short     = "cae"
  organization     = "eslz"
  environment      = "prod"
  enable_telemetry = true

  # Entra ID security groups for ESLZ persona separation
  entra_groups = {
    platform_admins = {
      display_name = "grp-${local.organization}-platform-admins-${local.environment}"
      description  = "Platform engineering administrators managing core ALZ platform scopes."
    }
    network_admins = {
      display_name = "grp-${local.organization}-network-admins-${local.environment}"
      description  = "Network administrators managing hub connectivity, firewall, and DNS."
    }
    security_readers = {
      display_name = "grp-${local.organization}-security-readers-${local.environment}"
      description  = "Security operations team with tenant-wide security visibility."
    }
    corp_contributors = {
      display_name = "grp-${local.organization}-corp-contributors-${local.environment}"
      description  = "Application teams operating workloads inside the corp management group."
    }
  }

  # Management group RBAC bindings (maps each Entra group to its ALZ management group scope)
  management_group_rbac = {
    platform_admins_platform = {
      group_key            = "platform_admins"
      role_definition_name = "Owner"
      management_group_id  = "platform"
      description          = "Platform admins manage shared platform management groups and subscriptions."
    }
    network_admins_connectivity = {
      group_key            = "network_admins"
      role_definition_name = "Network Contributor"
      management_group_id  = "connectivity"
      description          = "Network admins manage hub networking, firewall, and DNS in connectivity."
    }
    security_readers_root = {
      group_key            = "security_readers"
      role_definition_name = "Security Reader"
      management_group_id  = data.azuread_client_config.current.tenant_id
      description          = "Security team holds read-only security posture visibility across the tenant."
    }
    corp_contributors_corp = {
      group_key            = "corp_contributors"
      role_definition_name = "Contributor"
      management_group_id  = "corp"
      description          = "Corp application teams deploy and manage resources within corp landing zones."
    }
  }
}

# 1. Create Entra ID security groups
resource "azuread_group" "this" {
  for_each = local.entra_groups

  display_name     = each.value.display_name
  description      = each.value.description
  security_enabled = true
}

# 2. Assign Azure RBAC roles via AVM Role Assignment module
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
