output "subscription_ids" {
  description = "Map of vended Corp subscription IDs."
  value = {
    app_prod_01 = module.sub_corp_app_prod_01.subscription_id
  }
}

output "resource_group_ids" {
  description = "Map of resource group IDs created inside Corp subscriptions."
  value = {
    app_prod_01 = module.sub_corp_app_prod_01.resource_group_resource_ids
  }
}

output "virtual_network_ids" {
  description = "Map of Corp spoke virtual network resource IDs."
  value = {
    app_prod_01 = module.vnet_corp_app_prod_01.resource_id
  }
}
