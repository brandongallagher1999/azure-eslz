output "subscription_ids" {
  description = "Map of vended Sandbox subscription IDs."
  value = {
    team_01 = module.sub_sandbox_team_01.subscription_id
  }
}

output "resource_group_ids" {
  description = "Map of resource group IDs created inside Sandbox subscriptions."
  value = {
    team_01 = module.sub_sandbox_team_01.resource_group_resource_ids
  }
}

output "virtual_network_ids" {
  description = "Map of Sandbox virtual network resource IDs."
  value = {
    team_01 = module.vnet_sandbox_team_01.resource_id
  }
}
