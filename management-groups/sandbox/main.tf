locals {
  location              = "canadaeast"
  region_short          = "cae"
  workload              = "sbx-team"
  environment           = "sbx"
  instance              = "001"
  management_group_id   = "sandbox"
  subscription_workload = "DevTest"
  enable_telemetry      = true

  billing_scope     = "/providers/Microsoft.Billing/billingAccounts/0000000/enrollmentAccounts/000000"
  subscription_name = "sub-${local.workload}-${local.environment}-${local.instance}"

  address_space = ["10.210.0.0/16"]
  subnet_prefixes = {
    default = ["10.210.1.0/24"]
  }

  resource_providers = {
    "Microsoft.Compute" = []
    "Microsoft.Network" = []
    "Microsoft.Storage" = []
  }

  tags = {
    ManagementGroup = local.management_group_id
    Workload        = local.workload
    Environment     = local.environment
    Region          = local.location
    Owner           = "CloudEngineering"
    ManagedBy       = "Terraform"
    Framework       = "Azure-Verified-Modules"
  }
}

module "naming" {
  source  = "Azure/avm-utl-naming/azure"
  version = "~> 0.3"

  suffix = [local.workload, local.environment, local.region_short, local.instance]
}

module "naming_subnets" {
  for_each = toset(keys(local.subnet_prefixes))

  source  = "Azure/avm-utl-naming/azure"
  version = "~> 0.3"

  suffix = [each.key, local.environment, local.region_short, local.instance]
}

# 1. Vend subscription and resource group under the 'sandbox' management group
module "sub_sandbox_team_01" {
  source  = "Azure/avm-ptn-alz-sub-vending/azure"
  version = "~> 0.4"

  location                                          = local.location
  enable_telemetry                                  = local.enable_telemetry
  subscription_alias_enabled                        = true
  subscription_display_name                         = local.subscription_name
  subscription_alias_name                           = local.subscription_name
  subscription_billing_scope                        = local.billing_scope
  subscription_workload                             = local.subscription_workload
  subscription_management_group_association_enabled = true
  subscription_management_group_id                  = local.management_group_id
  subscription_tags                                 = local.tags

  subscription_register_resource_providers_enabled      = true
  subscription_register_resource_providers_and_features = local.resource_providers

  resource_group_creation_enabled = true
  resource_groups = {
    playground = {
      name     = module.naming.names.resource_group.name
      location = local.location
      tags     = local.tags
    }
  }
}

# 2. Deploy an isolated sandbox VNet inside the resource group created by the subscription module
module "vnet_sandbox_team_01" {
  source  = "Azure/avm-res-network-virtualnetwork/azurerm"
  version = "~> 0.23"

  name             = module.naming.names.virtual_network.name
  location         = local.location
  parent_id        = module.sub_sandbox_team_01.resource_group_resource_ids["playground"]
  address_space    = local.address_space
  enable_telemetry = local.enable_telemetry
  tags             = local.tags

  subnets = {
    for snet_key, prefixes in local.subnet_prefixes : snet_key => {
      name             = module.naming_subnets[snet_key].names.subnet.name
      address_prefixes = prefixes
    }
  }
}
