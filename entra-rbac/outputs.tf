output "entra_group_object_ids" {
  description = "Map of Entra ID security group keys to object IDs."
  value = {
    for key, group in azuread_group.this : key => group.object_id
  }
}

output "entra_group_display_names" {
  description = "Map of Entra ID security group keys to display names."
  value = {
    for key, group in azuread_group.this : key => group.display_name
  }
}

output "role_assignments" {
  description = "Azure Resource Manager role assignments created by avm-res-authorization-roleassignment."
  value       = module.role_assignments.role_assignments
}
