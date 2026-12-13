# One random suffix per account that has no explicit name, so generated
# names stay globally unique and stable across applies.
resource "random_string" "suffix" {
  for_each = { for k, v in var.storage_accounts : k => v if v.name == null }

  length  = 6
  upper   = false
  special = false
}

locals {
  account_names = {
    for k, v in var.storage_accounts : k => coalesce(
      v.name,
      try("${substr(replace(lower(k), "/[^a-z0-9]/", ""), 0, 18)}${random_string.suffix[k].result}", null)
    )
  }

  containers = merge([
    for k, v in var.storage_accounts : {
      for c in v.containers : "${k}/${c}" => { account_key = k, name = c }
    }
  ]...)
}

resource "azurerm_storage_account" "this" {
  for_each = var.storage_accounts

  name                = local.account_names[each.key]
  resource_group_name = coalesce(each.value.resource_group_name, var.resource_group_name)
  location            = coalesce(each.value.location, var.location)

  account_kind             = each.value.account_kind
  account_tier             = each.value.account_tier
  account_replication_type = each.value.replication_type
  access_tier              = each.value.access_tier

  # Secure defaults that callers cannot turn off
  https_traffic_only_enabled      = true
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false
  default_to_oauth_authentication = true

  shared_access_key_enabled = each.value.shared_access_key_enabled
  public_network_access     = each.value.public_network_access_enabled ? "Enabled" : "Disabled"

  blob_properties {
    versioning_enabled = each.value.blob_versioning_enabled

    delete_retention_policy {
      days = each.value.soft_delete_retention_days
    }

    container_delete_retention_policy {
      days = each.value.soft_delete_retention_days
    }
  }

  dynamic "network_rules" {
    for_each = length(each.value.allowed_ip_ranges) + length(each.value.allowed_subnet_ids) > 0 ? [1] : []
    content {
      default_action             = "Deny"
      bypass                     = ["AzureServices"]
      ip_rules                   = each.value.allowed_ip_ranges
      virtual_network_subnet_ids = each.value.allowed_subnet_ids
    }
  }

  tags = merge(var.tags, each.value.tags)
}

resource "azurerm_storage_container" "this" {
  for_each = local.containers

  name                  = each.value.name
  storage_account_id    = azurerm_storage_account.this[each.value.account_key].id
  container_access_type = "private"
}
