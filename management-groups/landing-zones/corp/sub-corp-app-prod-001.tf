# Configuration, network settings, resource providers, and tags for Subscription (sub-corp-app-prod-001).
locals {
  sub_corp_app_prod_001 = {
    location              = local.default_location
    region_short          = local.default_region_short
    workload              = "corp-app"
    environment           = "prod"
    instance              = "001"
    subscription_workload = "Production"

    address_space = ["10.110.0.0/16"]
    subnet_prefixes = {
      app  = ["10.110.1.0/24"]
      data = ["10.110.2.0/24"]
    }

    resource_providers = {
      "Microsoft.Compute"  = []
      "Microsoft.Network"  = []
      "Microsoft.Storage"  = []
      "Microsoft.KeyVault" = []
    }
  }

  sub_corp_app_prod_001_name = "sub-${local.sub_corp_app_prod_001.workload}-${local.sub_corp_app_prod_001.environment}-${local.sub_corp_app_prod_001.instance}"

  sub_corp_app_prod_001_tags = merge(local.common_tags, {
    Workload    = local.sub_corp_app_prod_001.workload
    Environment = local.sub_corp_app_prod_001.environment
    Region      = local.sub_corp_app_prod_001.location
    Owner       = "CorePlatform"
  })
}

# Resources: None (CAF naming utility)
# Purpose:   Generates CAF-compliant base names such as Virtual Network (vnet-corp-app-prod-cae-001) for Subscription (sub-corp-app-prod-001).
module "naming_corp_app_prod_001" {
  source  = "Azure/avm-utl-naming/azure"
  version = "~> 0.3"

  suffix = [
    local.sub_corp_app_prod_001.workload,
    local.sub_corp_app_prod_001.environment,
    local.sub_corp_app_prod_001.region_short,
    local.sub_corp_app_prod_001.instance,
  ]
}

# Resources: None (CAF naming utility)
# Purpose:   Generates CAF-compliant names for Resource Groups (rg-corp-app-network-prod-cae-001, rg-corp-app-workload-prod-cae-001).
module "naming_rg_corp_app_prod_001" {
  for_each = toset(["network", "workload"])

  source  = "Azure/avm-utl-naming/azure"
  version = "~> 0.3"

  suffix = [
    local.sub_corp_app_prod_001.workload,
    each.key,
    local.sub_corp_app_prod_001.environment,
    local.sub_corp_app_prod_001.region_short,
    local.sub_corp_app_prod_001.instance,
  ]
}

# Resources: None (CAF naming utility)
# Purpose:   Generates CAF-compliant names for Subnets (snet-app-prod-cae-001, snet-data-prod-cae-001) inside Virtual Network (vnet-corp-app-prod-cae-001).
module "naming_subnets_corp_app_prod_001" {
  for_each = toset(keys(local.sub_corp_app_prod_001.subnet_prefixes))

  source  = "Azure/avm-utl-naming/azure"
  version = "~> 0.3"

  suffix = [
    each.key,
    local.sub_corp_app_prod_001.environment,
    local.sub_corp_app_prod_001.region_short,
    local.sub_corp_app_prod_001.instance,
  ]
}

# Resources: Subscription Alias, Management Group Association, Resource Provider Registrations, Resource Groups
# Purpose:   Creates Subscription (sub-corp-app-prod-001), places it under Management Group (corp), and creates Resource Groups (rg-corp-app-network-prod-cae-001, rg-corp-app-workload-prod-cae-001).
module "sub_corp_app_prod_001" {
  source  = "Azure/avm-ptn-alz-sub-vending/azure"
  version = "~> 0.4"

  location                                          = local.sub_corp_app_prod_001.location
  enable_telemetry                                  = local.enable_telemetry
  subscription_alias_enabled                        = true
  subscription_display_name                         = local.sub_corp_app_prod_001_name
  subscription_alias_name                           = local.sub_corp_app_prod_001_name
  subscription_billing_scope                        = local.billing_scope
  subscription_workload                             = local.sub_corp_app_prod_001.subscription_workload
  subscription_management_group_association_enabled = true
  subscription_management_group_id                  = local.management_group_id
  subscription_tags                                 = local.sub_corp_app_prod_001_tags

  subscription_register_resource_providers_enabled      = true
  subscription_register_resource_providers_and_features = local.sub_corp_app_prod_001.resource_providers

  resource_group_creation_enabled = true
  resource_groups = {
    for rg_key in keys(module.naming_rg_corp_app_prod_001) : rg_key => {
      name     = module.naming_rg_corp_app_prod_001[rg_key].names.resource_group.name
      location = local.sub_corp_app_prod_001.location
      tags     = local.sub_corp_app_prod_001_tags
    }
  }
}

# Resources: Virtual Network, Subnets, Virtual Network Peerings (hub and reverse)
# Purpose:   Deploys Virtual Network (vnet-corp-app-prod-cae-001) into Resource Group (rg-corp-app-network-prod-cae-001) and peers it with Virtual Network (vnet-alz-conn-prod-cae-001).
module "vnet_corp_app_prod_001" {
  source  = "Azure/avm-res-network-virtualnetwork/azurerm"
  version = "~> 0.23"

  name             = module.naming_corp_app_prod_001.names.virtual_network.name
  location         = local.sub_corp_app_prod_001.location
  parent_id        = module.sub_corp_app_prod_001.resource_group_resource_ids["network"]
  address_space    = local.sub_corp_app_prod_001.address_space
  enable_telemetry = local.enable_telemetry
  tags             = local.sub_corp_app_prod_001_tags

  subnets = {
    for snet_key, prefixes in local.sub_corp_app_prod_001.subnet_prefixes : snet_key => {
      name             = module.naming_subnets_corp_app_prod_001[snet_key].names.subnet.name
      address_prefixes = prefixes
    }
  }

  peerings = {
    to_hub = {
      name                               = "peer-${module.naming_corp_app_prod_001.names.virtual_network.name}-to-hub"
      remote_virtual_network_resource_id = data.terraform_remote_state.connectivity.outputs.sub_alz_conn_prod_001_hub_virtual_network_ids["primary"]
      allow_forwarded_traffic            = true
      allow_virtual_network_access       = true
      create_reverse_peering             = true
      reverse_name                       = "peer-hub-to-${module.naming_corp_app_prod_001.names.virtual_network.name}"
    }
  }
}

# Exposes the vended ID for Subscription (sub-corp-app-prod-001).
output "sub_corp_app_prod_001_subscription_id" {
  description = "Subscription ID vended for sub-corp-app-prod-001."
  value       = module.sub_corp_app_prod_001.subscription_id
}

# Exposes the resource IDs of Resource Groups (rg-corp-app-network-prod-cae-001, rg-corp-app-workload-prod-cae-001) in Subscription (sub-corp-app-prod-001).
output "sub_corp_app_prod_001_resource_group_ids" {
  description = "Resource group IDs created inside sub-corp-app-prod-001."
  value       = module.sub_corp_app_prod_001.resource_group_resource_ids
}

# Exposes the resource ID of Virtual Network (vnet-corp-app-prod-cae-001) in Subscription (sub-corp-app-prod-001).
output "sub_corp_app_prod_001_virtual_network_id" {
  description = "Resource ID of the Corp spoke virtual network in sub-corp-app-prod-001."
  value       = module.vnet_corp_app_prod_001.resource_id
}
