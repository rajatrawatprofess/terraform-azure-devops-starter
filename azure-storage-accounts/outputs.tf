output "resource_group_name" {
  description = "Name of the resource group."
  value       = azurerm_resource_group.main.name
}

output "storage_accounts" {
  description = "Created storage accounts with id, name and blob endpoint."
  value       = module.storage_accounts.storage_accounts
}

output "container_ids" {
  description = "Container resource IDs, keyed by \"<account key>/<container>\"."
  value       = module.storage_accounts.container_ids
}
