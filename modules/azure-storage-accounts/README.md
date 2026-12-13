# Module: azure-storage-accounts

Creates any number of Azure Storage accounts, and their private blob containers, from one map.

## Usage

```hcl
module "storage_accounts" {
  source = "../modules/azure-storage-accounts"

  resource_group_name = "rg-storage"
  location            = "westeurope"
  tags                = { managed_by = "terraform" }

  storage_accounts = {
    app  = { containers = ["data"] }
    logs = { access_tier = "Cool", containers = ["logs"] }
    backup = {
      name              = "stbackupprod001"
      replication_type  = "GRS"
      allowed_ip_ranges = ["203.0.113.10"]
    }
  }
}
```

The calling configuration must configure the `azurerm` provider. Set `storage_use_azuread = true` there, because account keys are disabled by default and containers are then created through Microsoft Entra ID. The identity running Terraform needs **Storage Blob Data Contributor** (or higher) on the accounts.

## Naming

Each map key is a short logical name. If an account has no `name`, its name is the key (lowercased, with non-alphanumerics removed, max 18 chars) plus a 6-character random suffix, for example `app` becomes `appk3x9q2`. Set `name` for an exact, globally unique name (3-24 lowercase letters and numbers).

## Secure defaults

Always on, cannot be turned off:
- HTTPS only, minimum TLS 1.2
- No anonymous (public) blob access; containers are `private`
- Entra ID is the default auth in the Azure portal

On by default, can be changed per account:
- Account keys / SAS disabled (`shared_access_key_enabled = false`)
- Blob versioning, and 7-day soft delete for blobs and containers
- IP / subnet firewall (`Deny` by default) whenever `allowed_ip_ranges` or `allowed_subnet_ids` is set

## Inputs

| Name | Description | Default |
|------|-------------|---------|
| `resource_group_name` | Default resource group | required |
| `location` | Default region | required |
| `tags` | Tags for every account, merged with per-account tags | `{}` |
| `storage_accounts` | Map of accounts (attributes below) | required |

Per-account attributes, all optional:

| Attribute | Default |
|-----------|---------|
| `name` | key + random suffix |
| `resource_group_name` | module `resource_group_name` |
| `location` | module `location` |
| `account_kind` | `StorageV2` |
| `account_tier` | `Standard` |
| `replication_type` | `LRS` |
| `access_tier` | `Hot` |
| `shared_access_key_enabled` | `false` |
| `public_network_access_enabled` | `true` |
| `allowed_ip_ranges` | `[]` |
| `allowed_subnet_ids` | `[]` |
| `blob_versioning_enabled` | `true` |
| `soft_delete_retention_days` | `7` |
| `containers` | `[]` |
| `tags` | `{}` |

## Outputs

- `storage_accounts`: map of key to `{ id, name, resource_group_name, primary_blob_endpoint }`
- `storage_account_ids`: map of key to resource ID
- `container_ids`: map of `"<key>/<container>"` to container ID

## Tests

Offline tests with mocked providers (Terraform 1.7+), no Azure credentials needed:

```bash
cd modules/azure-storage-accounts
terraform init
terraform test
```
