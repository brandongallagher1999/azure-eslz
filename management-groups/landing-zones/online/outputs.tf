output "subscription_ids" {
  description = "Map of vended Online subscription IDs."
  value = {
    web_prod_01 = module.sub_online_web_prod_01.subscription_id
  }
}

output "resource_group_ids" {
  description = "Map of resource group IDs created inside Online subscriptions."
  value = {
    web_prod_01 = module.sub_online_web_prod_01.resource_group_resource_ids
  }
}

output "virtual_network_ids" {
  description = "Map of Online virtual network resource IDs."
  value = {
    web_prod_01 = module.vnet_online_web_prod_01.resource_id
  }
}
