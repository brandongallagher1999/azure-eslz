# Configuration, hub CIDR, enabled hub services, and tags for Subscription (sub-alz-conn-prod-001).
locals {
  sub_alz_conn_prod_001 = {
    location                     = local.default_location
    region_short                 = local.default_region_short
    workload                     = "alz-conn"
    environment                  = "prod"
    instance                     = "001"
    subscription_workload        = "Production"
    hub_address_space            = "10.100.0.0/20"
    dns_servers                  = []
    ddos_protection_plan_enabled = false

    hub_enabled_resources = {
      firewall                              = true
      firewall_policy                       = true
      bastion                               = true
      virtual_network_gateway_express_route = false
      virtual_network_gateway_vpn           = false
      private_dns_zones                     = true
      private_dns_resolver                  = false
      dns_resolver_policy                   = false
      nat_gateway                           = false
    }

    resource_providers = {
      "Microsoft.Compute" = []
      "Microsoft.Network" = []
      "Microsoft.Storage" = []
    }
  }

  sub_alz_conn_prod_001_name = "sub-${local.sub_alz_conn_prod_001.workload}-${local.sub_alz_conn_prod_001.environment}-${local.sub_alz_conn_prod_001.instance}"

  sub_alz_conn_prod_001_tags = merge(local.common_tags, {
    Workload    = local.sub_alz_conn_prod_001.workload
    Environment = local.sub_alz_conn_prod_001.environment
    Region      = local.sub_alz_conn_prod_001.location
  })
}

# Resources: None (CAF naming utility)
# Purpose:   Generates CAF-compliant names for Resource Group (rg-alz-conn-prod-cae-001) and Virtual Network (vnet-alz-conn-prod-cae-001).
module "naming_alz_conn_prod_001" {
  source  = "Azure/avm-utl-naming/azure"
  version = "~> 0.3"

  suffix = [
    local.sub_alz_conn_prod_001.workload,
    local.sub_alz_conn_prod_001.environment,
    local.sub_alz_conn_prod_001.region_short,
    local.sub_alz_conn_prod_001.instance,
  ]
}

# Resources: Subscription Alias, Management Group Association, Resource Provider Registrations, Resource Group
# Purpose:   Creates Subscription (sub-alz-conn-prod-001), places it under Management Group (connectivity), and creates Resource Group (rg-alz-conn-prod-cae-001).
module "sub_alz_conn_prod_001" {
  source  = "Azure/avm-ptn-alz-sub-vending/azure"
  version = "~> 0.4"

  location                                          = local.sub_alz_conn_prod_001.location
  enable_telemetry                                  = local.enable_telemetry
  subscription_alias_enabled                        = true
  subscription_display_name                         = local.sub_alz_conn_prod_001_name
  subscription_alias_name                           = local.sub_alz_conn_prod_001_name
  subscription_billing_scope                        = local.billing_scope
  subscription_workload                             = local.sub_alz_conn_prod_001.subscription_workload
  subscription_management_group_association_enabled = true
  subscription_management_group_id                  = local.management_group_id
  subscription_tags                                 = local.sub_alz_conn_prod_001_tags

  subscription_register_resource_providers_enabled      = true
  subscription_register_resource_providers_and_features = local.sub_alz_conn_prod_001.resource_providers

  resource_group_creation_enabled = true
  resource_groups = {
    connectivity = {
      name     = module.naming_alz_conn_prod_001.names.resource_group.name
      location = local.sub_alz_conn_prod_001.location
      tags     = local.sub_alz_conn_prod_001_tags
    }
  }
}

# Subscription-scoped AzAPI provider targeting Subscription (sub-alz-conn-prod-001).
provider "azapi" {
  alias           = "sub_alz_conn_prod_001"
  subscription_id = module.sub_alz_conn_prod_001.subscription_id
}

# Subscription-scoped AzureRM provider targeting Subscription (sub-alz-conn-prod-001).
provider "azurerm" {
  alias           = "sub_alz_conn_prod_001"
  subscription_id = module.sub_alz_conn_prod_001.subscription_id

  features {
    resource_group {
      prevent_deletion_if_contains_resources = true
    }
  }
}

# Resources: Hub Virtual Network, Subnets, Azure Firewall, Firewall Policy, Public IPs, Azure Bastion, Route Tables, Private DNS Zones
# Purpose:   Deploys Virtual Network (vnet-alz-conn-prod-cae-001), Azure Firewall, Azure Bastion, and Private DNS Zones into Resource Group (rg-alz-conn-prod-cae-001).
module "conn_alz_conn_prod_001" {
  source  = "Azure/avm-ptn-alz-connectivity-hub-and-spoke-vnet/azurerm"
  version = "~> 0.18"

  providers = {
    azapi   = azapi.sub_alz_conn_prod_001
    azurerm = azurerm.sub_alz_conn_prod_001
  }

  location         = local.sub_alz_conn_prod_001.location
  enable_telemetry = local.enable_telemetry
  tags             = local.sub_alz_conn_prod_001_tags

  default_naming_convention = {
    virtual_network_name = module.naming_alz_conn_prod_001.names.virtual_network.name
  }

  hub_and_spoke_networks_settings = {
    enabled_resources = {
      ddos_protection_plan = local.sub_alz_conn_prod_001.ddos_protection_plan_enabled
    }
  }

  hub_virtual_networks = {
    primary = {
      is_primary                = true
      location                  = local.sub_alz_conn_prod_001.location
      default_parent_id         = module.sub_alz_conn_prod_001.resource_group_resource_ids["connectivity"]
      default_hub_address_space = local.sub_alz_conn_prod_001.hub_address_space
      enabled_resources         = local.sub_alz_conn_prod_001.hub_enabled_resources

      hub_virtual_network = {
        name          = module.naming_alz_conn_prod_001.names.virtual_network.name
        address_space = [local.sub_alz_conn_prod_001.hub_address_space]
        dns_servers   = local.sub_alz_conn_prod_001.dns_servers
      }
    }
  }

  depends_on = [module.sub_alz_conn_prod_001]
}

# Exposes the vended ID for Subscription (sub-alz-conn-prod-001).
output "sub_alz_conn_prod_001_subscription_id" {
  description = "Subscription ID vended for sub-alz-conn-prod-001."
  value       = module.sub_alz_conn_prod_001.subscription_id
}

# Exposes the resource ID of Resource Group (rg-alz-conn-prod-cae-001) in Subscription (sub-alz-conn-prod-001).
output "sub_alz_conn_prod_001_resource_group_ids" {
  description = "Resource group IDs created inside sub-alz-conn-prod-001."
  value       = module.sub_alz_conn_prod_001.resource_group_resource_ids
}

# Exposes the resource ID of Virtual Network (vnet-alz-conn-prod-cae-001) in Subscription (sub-alz-conn-prod-001).
output "sub_alz_conn_prod_001_hub_virtual_network_ids" {
  description = "Map of hub virtual network resource IDs created in sub-alz-conn-prod-001."
  value       = module.conn_alz_conn_prod_001.virtual_network_resource_ids
}
