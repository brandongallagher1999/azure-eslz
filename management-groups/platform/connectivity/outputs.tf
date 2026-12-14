output "resource_group_id" {
  description = "Resource ID of the connectivity hub resource group."
  value       = module.rg_connectivity.resource_id
}

output "hub_virtual_network_ids" {
  description = "Map of hub virtual network resource IDs."
  value       = module.connectivity.virtual_network_resource_ids
}
