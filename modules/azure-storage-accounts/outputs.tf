output "storage_accounts" {
  description = "Created accounts, keyed like var.storage_accounts."
  value = {
    for k, sa in azurerm_storage_account.this : k => {
      id                    = sa.id
      name                  = sa.name
      resource_group_name   = sa.resource_group_name
      primary_blob_endpoint = sa.primary_blob_endpoint
    }
  }
}

output "storage_account_ids" {
  description = "Map of key to storage account resource ID."
  value       = { for k, sa in azurerm_storage_account.this : k => sa.id }
}

output "container_ids" {
  description = "Map of \"<account key>/<container>\" to container resource ID."
  value       = { for k, c in azurerm_storage_container.this : k => c.id }
}
