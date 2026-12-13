# Azure storage account

Terraform configuration that creates an Azure Storage account with secure defaults.

## What it creates

- A resource group
- A `StorageV2` storage account (Standard, LRS by default) with a random suffix so the name is globally unique
- Private blob containers (`data` by default)

## Secure defaults

- HTTPS only, minimum TLS 1.2
- No anonymous (public) blob access, and containers are `private`
- Shared key / SAS access disabled, so access goes through Microsoft Entra ID (Azure RBAC)
- Blob versioning on, with 7-day soft delete for blobs and containers
- Optional IP firewall: set `allowed_ip_ranges` to deny everything else

## Prerequisites

- Terraform 1.5 or newer
- Azure CLI signed in (`az login`), or a service principal via `ARM_*` environment variables
- To read or write blobs, your identity needs a data-plane role such as **Storage Blob Data Contributor** on the account. Because shared keys are disabled, the provider also uses Entra ID to create containers, so the identity running Terraform needs that role too.

## Usage

```bash
cd azure-storage-account
cp terraform.tfvars.example terraform.tfvars   # edit as needed
terraform init
terraform plan
terraform apply
```

Upload a file with your Entra ID login:

```bash
az storage blob upload --auth-mode login \
  --account-name "$(terraform output -raw storage_account_name)" \
  --container-name data --file ./hello.txt --name hello.txt
```

Tear it down when done:

```bash
terraform destroy
```

## Inputs

| Name | Description | Default |
|------|-------------|---------|
| `subscription_id` | Azure subscription ID (null = `ARM_SUBSCRIPTION_ID` / az CLI default) | `null` |
| `location` | Azure region | `westeurope` |
| `resource_group_name` | Resource group to create | `rg-storage-demo` |
| `storage_account_prefix` | Name prefix, 3-18 lowercase letters/numbers | `stdemo` |
| `account_tier` | `Standard` or `Premium` | `Standard` |
| `replication_type` | `LRS`, `GRS`, `RAGRS`, `ZRS`, `GZRS`, `RAGZRS` | `LRS` |
| `access_tier` | `Hot`, `Cool` or `Cold` | `Hot` |
| `shared_access_key_enabled` | Allow account keys / SAS | `false` |
| `public_network_access_enabled` | Allow public network access | `true` |
| `allowed_ip_ranges` | IPs/CIDRs allowed through the firewall | `[]` |
| `blob_versioning_enabled` | Keep blob versions | `true` |
| `soft_delete_retention_days` | Soft delete retention (1-365) | `7` |
| `container_names` | Private containers to create | `["data"]` |
| `tags` | Tags applied to all resources | see `variables.tf` |

## Outputs

`resource_group_name`, `storage_account_name`, `storage_account_id`, `primary_blob_endpoint`, `container_names`

## Note

State is stored locally. For team use, add an `azurerm` backend block to `versions.tf`.
