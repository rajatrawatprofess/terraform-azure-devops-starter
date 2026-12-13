# Azure storage accounts (bulk)

Example that creates a resource group and several secure Azure Storage accounts with the [`azure-storage-accounts` module](../modules/azure-storage-accounts).

By default it creates two accounts, `app` (with a `data` container) and `logs` (Cool tier, with a `logs` container). Add more by adding entries to `storage_accounts`.

## Prerequisites

- Terraform 1.5 or newer
- Azure CLI signed in (`az login`), or a service principal via `ARM_*` environment variables
- **Storage Blob Data Contributor** for the identity running Terraform, since account keys are disabled and containers are created through Entra ID

## Usage

```bash
cd azure-storage-accounts
cp terraform.tfvars.example terraform.tfvars   # edit the accounts
terraform init
terraform plan
terraform apply
```

Define accounts in `terraform.tfvars`:

```hcl
storage_accounts = {
  app    = { containers = ["data", "uploads"] }
  logs   = { access_tier = "Cool", soft_delete_retention_days = 30, containers = ["logs"] }
  backup = { name = "stbackupdemo001", replication_type = "GRS", allowed_ip_ranges = ["203.0.113.10"] }
}
```

See the [module README](../modules/azure-storage-accounts/README.md) for every attribute and its default.

Tear it down when done:

```bash
terraform destroy
```

## Outputs

`resource_group_name`, `storage_accounts` (id, name, blob endpoint per account), `container_ids`

## Note

State is stored locally. For team use, add an `azurerm` backend block to `versions.tf`.
