output "log_analytics_workspace_id" {
  description = "Resource ID of the centralized platform Log Analytics workspace."
  value       = module.management.resource_id
}

output "data_collection_rule_ids" {
  description = "Map of Azure Monitor Agent Data Collection Rule resource IDs."
  value       = module.management.data_collection_rule_ids
}

output "user_assigned_identity_ids" {
  description = "Map of user-assigned managed identity resource IDs created by the management module."
  value       = module.management.user_assigned_identity_ids
}
