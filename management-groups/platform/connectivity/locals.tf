# Shared defaults and tagging inherited by all Subscription files under Management Group (connectivity).
locals {
  management_group_id  = "connectivity"
  default_location     = "canadaeast"
  default_region_short = "cae"
  enable_telemetry     = true
  billing_scope        = "/providers/Microsoft.Billing/billingAccounts/0000000/enrollmentAccounts/000000"

  common_tags = {
    ManagementGroup = local.management_group_id
    ManagedBy       = "Terraform"
    Framework       = "Azure-Verified-Modules"
  }
}
