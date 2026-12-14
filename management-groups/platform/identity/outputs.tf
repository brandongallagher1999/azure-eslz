output "subscription_id" {
  description = "Subscription ID created by sub_platform_identity_01."
  value       = module.sub_platform_identity_01.subscription_id
}

output "resource_group_ids" {
  description = "Resource group IDs created inside the identity subscription."
  value       = module.sub_platform_identity_01.resource_group_resource_ids
}

output "virtual_network_id" {
  description = "Resource ID of the identity spoke virtual network."
  value       = module.vnet_platform_identity_01.resource_id
}
