output "management_group_resource_ids" {
  description = "Map of ALZ management group resource IDs created by avm-ptn-alz."
  value       = module.alz.management_group_resource_ids
}
