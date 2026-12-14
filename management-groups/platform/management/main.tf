locals {
  subscription_id  = "00000000-0000-0000-0000-000000000001" # Replace with Platform Management subscription ID
  location         = "canadaeast"
  region_short     = "cae"
  workload         = "alz-mgmt"
  environment      = "prod"
  instance         = "001"
  enable_telemetry = true
  enable_sentinel  = false

  tags = {
    ManagementGroup = "management"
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

module "management" {
  source  = "Azure/avm-ptn-alz-management/azurerm"
  version = "~> 0.10"

  location                     = local.location
  resource_group_name          = module.naming.names.resource_group.name
  log_analytics_workspace_name = module.naming.names.log_analytics_workspace.name
  automation_account_name      = module.naming.names.automation_account.name
  sentinel_onboarding          = local.enable_sentinel ? { default = {} } : {}
  enable_telemetry             = local.enable_telemetry
  tags                         = local.tags
}
