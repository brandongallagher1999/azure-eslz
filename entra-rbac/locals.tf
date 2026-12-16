# Defines Entra ID Security Groups and Management Group RBAC role bindings.
locals {
  location         = "canadaeast"
  region_short     = "cae"
  organization     = "eslz"
  environment      = "prod"
  enable_telemetry = true

  # Entra ID Security Groups (grp-eslz-*) for ESLZ persona separation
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

  # Role Assignments mapping each Entra ID Security Group to its target Management Group (platform, connectivity, Tenant Root Group, corp)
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
