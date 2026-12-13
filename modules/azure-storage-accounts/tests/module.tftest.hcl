# Offline unit test: `terraform init && terraform test` (Terraform 1.7+).
mock_provider "azurerm" {
  mock_resource "azurerm_storage_account" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Storage/storageAccounts/mock"
    }
  }
}
mock_provider "random" {
  mock_resource "random_string" {
    defaults = { result = "abc123" }
  }
}

variables {
  resource_group_name = "rg-test"
  location            = "westeurope"
  tags                = { env = "test" }
  storage_accounts = {
    "my-app" = { containers = ["data", "uploads"] }
    logs     = { access_tier = "Cool", location = "northeurope", containers = ["logs"] }
    backup   = { name = "stbackupexact01", replication_type = "GRS", allowed_ip_ranges = ["203.0.113.10"], tags = { tier = "critical" } }
  }
}

run "creates_accounts_in_bulk" {
  command = apply

  assert {
    condition     = length(azurerm_storage_account.this) == 3
    error_message = "Expected 3 storage accounts."
  }
  assert {
    condition     = azurerm_storage_account.this["my-app"].name == "myappabc123"
    error_message = "Generated name should be the sanitised key plus suffix."
  }
  assert {
    condition     = azurerm_storage_account.this["backup"].name == "stbackupexact01"
    error_message = "Explicit name should be used as is."
  }
  assert {
    condition     = length(random_string.suffix) == 2
    error_message = "Only accounts without a name should get a suffix."
  }
  assert {
    condition     = azurerm_storage_account.this["logs"].location == "northeurope" && azurerm_storage_account.this["my-app"].location == "westeurope"
    error_message = "Per-account location should override the default."
  }
  assert {
    condition     = length(azurerm_storage_container.this) == 3 && contains(keys(azurerm_storage_container.this), "my-app/uploads")
    error_message = "Containers should be flattened per account."
  }
  assert {
    condition = alltrue([for sa in azurerm_storage_account.this :
      sa.https_traffic_only_enabled && sa.min_tls_version == "TLS1_2" &&
      !sa.allow_nested_items_to_be_public && !sa.shared_access_key_enabled &&
    sa.public_network_access == "Enabled"])
    error_message = "Secure defaults must apply to every account."
  }
  assert {
    condition     = length(azurerm_storage_account.this["backup"].network_rules) == 1 && length(azurerm_storage_account.this["my-app"].network_rules) == 0
    error_message = "Firewall rules only where IPs are given."
  }
  assert {
    condition     = azurerm_storage_account.this["backup"].tags == tomap({ env = "test", tier = "critical" })
    error_message = "Tags should merge."
  }
}

run "rejects_bad_name" {
  command = plan
  variables {
    storage_accounts = { bad = { name = "Bad_Name" } }
  }
  expect_failures = [var.storage_accounts]
}

run "rejects_bad_replication" {
  command = plan
  variables {
    storage_accounts = { a = { replication_type = "XYZ" } }
  }
  expect_failures = [var.storage_accounts]
}
