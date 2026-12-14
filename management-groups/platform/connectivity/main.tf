locals {
  subscription_id  = "00000000-0000-0000-0000-000000000002" # Replace with Platform Connectivity subscription ID
  location         = "canadaeast"
  region_short     = "cae"
  workload         = "alz-conn"
  environment      = "prod"
  instance         = "001"
  enable_telemetry = true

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

  tags = {
    ManagementGroup = "connectivity"
    Workload        = local.workload
    Environment     = local.environment
    Region          = local.location
    ManagedBy       = "Terraform"
    Framework       = "Azure-Verified-Modules"
  }
}

module "naming" {
  source  = "Azure/avm-utl-naming/azure"
  version = "~> 0.3"

  suffix = [local.workload, local.environment, local.region_short, local.instance]
}

module "rg_connectivity" {
  source  = "Azure/avm-res-resources-resourcegroup/azurerm"
  version = "~> 0.5"

  name             = module.naming.names.resource_group.name
  location         = local.location
  enable_telemetry = local.enable_telemetry
  tags             = local.tags
}

module "connectivity" {
  source  = "Azure/avm-ptn-alz-connectivity-hub-and-spoke-vnet/azurerm"
  version = "~> 0.18"

  location         = local.location
  enable_telemetry = local.enable_telemetry
  tags             = local.tags

  default_naming_convention = {
    virtual_network_name = module.naming.names.virtual_network.name
  }

  hub_and_spoke_networks_settings = {
    enabled_resources = {
      ddos_protection_plan = local.ddos_protection_plan_enabled
    }
  }

  hub_virtual_networks = {
    primary = {
      is_primary                = true
      location                  = local.location
      default_parent_id         = module.rg_connectivity.resource_id
      default_hub_address_space = local.hub_address_space
      enabled_resources         = local.hub_enabled_resources

      hub_virtual_network = {
        name          = module.naming.names.virtual_network.name
        address_space = [local.hub_address_space]
        dns_servers   = local.dns_servers
      }
    }
  }
}
