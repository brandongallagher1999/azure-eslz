# Configuration, network settings, resource providers, and tags for Subscription (sub-sbx-team-001).
locals {
  sub_sbx_team_001 = {
    location              = local.default_location
    region_short          = local.default_region_short
    workload              = "sbx-team"
    environment           = "sbx"
    instance              = "001"
    subscription_workload = "DevTest"

    address_space = ["10.210.0.0/16"]
    subnet_prefixes = {
      default = ["10.210.1.0/24"]
    }

    resource_providers = {
      "Microsoft.Compute" = []
      "Microsoft.Network" = []
      "Microsoft.Storage" = []
    }
  }

  sub_sbx_team_001_name = "sub-${local.sub_sbx_team_001.workload}-${local.sub_sbx_team_001.environment}-${local.sub_sbx_team_001.instance}"

  sub_sbx_team_001_tags = merge(local.common_tags, {
    Workload    = local.sub_sbx_team_001.workload
    Environment = local.sub_sbx_team_001.environment
    Region      = local.sub_sbx_team_001.location
    Owner       = "CloudEngineering"
  })
}

# Resources: None (CAF naming utility)
# Purpose:   Generates CAF-compliant names for Resource Group (rg-sbx-team-sbx-cae-001) and Virtual Network (vnet-sbx-team-sbx-cae-001) in Subscription (sub-sbx-team-001).
module "naming_sbx_team_001" {
  source  = "Azure/avm-utl-naming/azure"
  version = "~> 0.3"

  suffix = [
    local.sub_sbx_team_001.workload,
    local.sub_sbx_team_001.environment,
    local.sub_sbx_team_001.region_short,
    local.sub_sbx_team_001.instance,
  ]
}

# Resources: None (CAF naming utility)
# Purpose:   Generates CAF-compliant names for Subnet (snet-default-sbx-cae-001) inside Virtual Network (vnet-sbx-team-sbx-cae-001).
module "naming_subnets_sbx_team_001" {
  for_each = toset(keys(local.sub_sbx_team_001.subnet_prefixes))

  source  = "Azure/avm-utl-naming/azure"
  version = "~> 0.3"

  suffix = [
    each.key,
    local.sub_sbx_team_001.environment,
    local.sub_sbx_team_001.region_short,
    local.sub_sbx_team_001.instance,
  ]
}

# Resources: Subscription Alias, Management Group Association, Resource Provider Registrations, Resource Group
# Purpose:   Creates Subscription (sub-sbx-team-001), places it under Management Group (sandbox), and creates Resource Group (rg-sbx-team-sbx-cae-001).
module "sub_sbx_team_001" {
  source  = "Azure/avm-ptn-alz-sub-vending/azure"
  version = "~> 0.4"

  location                                          = local.sub_sbx_team_001.location
  enable_telemetry                                  = local.enable_telemetry
  subscription_alias_enabled                        = true
  subscription_display_name                         = local.sub_sbx_team_001_name
  subscription_alias_name                           = local.sub_sbx_team_001_name
  subscription_billing_scope                        = local.billing_scope
  subscription_workload                             = local.sub_sbx_team_001.subscription_workload
  subscription_management_group_association_enabled = true
  subscription_management_group_id                  = local.management_group_id
  subscription_tags                                 = local.sub_sbx_team_001_tags

  subscription_register_resource_providers_enabled      = true
  subscription_register_resource_providers_and_features = local.sub_sbx_team_001.resource_providers

  resource_group_creation_enabled = true
  resource_groups = {
    playground = {
      name     = module.naming_sbx_team_001.names.resource_group.name
      location = local.sub_sbx_team_001.location
      tags     = local.sub_sbx_team_001_tags
    }
  }
}

# Resources: Virtual Network, Subnets
# Purpose:   Deploys Virtual Network (vnet-sbx-team-sbx-cae-001) and Subnet (snet-default-sbx-cae-001) into Resource Group (rg-sbx-team-sbx-cae-001).
module "vnet_sbx_team_001" {
  source  = "Azure/avm-res-network-virtualnetwork/azurerm"
  version = "~> 0.23"

  name             = module.naming_sbx_team_001.names.virtual_network.name
  location         = local.sub_sbx_team_001.location
  parent_id        = module.sub_sbx_team_001.resource_group_resource_ids["playground"]
  address_space    = local.sub_sbx_team_001.address_space
  enable_telemetry = local.enable_telemetry
  tags             = local.sub_sbx_team_001_tags

  subnets = {
    for snet_key, prefixes in local.sub_sbx_team_001.subnet_prefixes : snet_key => {
      name             = module.naming_subnets_sbx_team_001[snet_key].names.subnet.name
      address_prefixes = prefixes
    }
  }
}

# Exposes the vended ID for Subscription (sub-sbx-team-001).
output "sub_sbx_team_001_subscription_id" {
  description = "Subscription ID vended for sub-sbx-team-001."
  value       = module.sub_sbx_team_001.subscription_id
}

# Exposes the resource ID of Resource Group (rg-sbx-team-sbx-cae-001) in Subscription (sub-sbx-team-001).
output "sub_sbx_team_001_resource_group_ids" {
  description = "Resource group IDs created inside sub-sbx-team-001."
  value       = module.sub_sbx_team_001.resource_group_resource_ids
}

# Exposes the resource ID of Virtual Network (vnet-sbx-team-sbx-cae-001) in Subscription (sub-sbx-team-001).
output "sub_sbx_team_001_virtual_network_id" {
  description = "Resource ID of the isolated Sandbox virtual network in sub-sbx-team-001."
  value       = module.vnet_sbx_team_001.resource_id
}
