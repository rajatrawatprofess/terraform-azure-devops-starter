variable "subscription_id" {
  description = "Azure subscription ID. Leave null to use ARM_SUBSCRIPTION_ID or the az CLI default."
  type        = string
  default     = null
}

variable "location" {
  description = "Azure region for all resources."
  type        = string
  default     = "westeurope"
}

variable "resource_group_name" {
  description = "Name of the resource group to create."
  type        = string
  default     = "rg-storage-demo"
}

variable "storage_account_prefix" {
  description = "Prefix for the storage account name. A 6-character random suffix is appended."
  type        = string
  default     = "stdemo"

  validation {
    condition     = can(regex("^[a-z0-9]{3,18}$", var.storage_account_prefix))
    error_message = "Use 3-18 lowercase letters and numbers."
  }
}

variable "account_tier" {
  description = "Performance tier: Standard or Premium."
  type        = string
  default     = "Standard"

  validation {
    condition     = contains(["Standard", "Premium"], var.account_tier)
    error_message = "Must be Standard or Premium."
  }
}

variable "replication_type" {
  description = "Replication type: LRS, GRS, RAGRS, ZRS, GZRS or RAGZRS."
  type        = string
  default     = "LRS"

  validation {
    condition     = contains(["LRS", "GRS", "RAGRS", "ZRS", "GZRS", "RAGZRS"], var.replication_type)
    error_message = "Must be one of LRS, GRS, RAGRS, ZRS, GZRS, RAGZRS."
  }
}

variable "access_tier" {
  description = "Default access tier for blobs: Hot, Cool or Cold."
  type        = string
  default     = "Hot"
}

variable "shared_access_key_enabled" {
  description = "Allow access with account keys / SAS. Disabled by default so only Entra ID auth works."
  type        = bool
  default     = false
}

variable "public_network_access_enabled" {
  description = "Allow access from public networks. Combine with allowed_ip_ranges to restrict it."
  type        = bool
  default     = true
}

variable "allowed_ip_ranges" {
  description = "Public IPs or CIDRs allowed through the firewall. Empty = no firewall rules."
  type        = list(string)
  default     = []
}

variable "blob_versioning_enabled" {
  description = "Keep previous versions of blobs."
  type        = bool
  default     = true
}

variable "soft_delete_retention_days" {
  description = "Days to keep deleted blobs and containers (1-365)."
  type        = number
  default     = 7

  validation {
    condition     = var.soft_delete_retention_days >= 1 && var.soft_delete_retention_days <= 365
    error_message = "Must be between 1 and 365."
  }
}

variable "container_names" {
  description = "Private blob containers to create."
  type        = list(string)
  default     = ["data"]
}

variable "tags" {
  description = "Tags applied to all resources."
  type        = map(string)
  default = {
    project    = "terraform-azure-devops-starter"
    managed_by = "terraform"
  }
}
