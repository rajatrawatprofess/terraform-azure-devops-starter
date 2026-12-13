variable "resource_group_name" {
  description = "Default resource group for accounts that don't set their own."
  type        = string
}

variable "location" {
  description = "Default Azure region for accounts that don't set their own."
  type        = string
}

variable "tags" {
  description = "Tags applied to every account. Merged with each account's own tags."
  type        = map(string)
  default     = {}
}

variable "storage_accounts" {
  description = <<-EOT
    Storage accounts to create, keyed by a short logical name.
    If `name` is not set, the account is named from the key (lowercased,
    non-alphanumerics removed) plus a 6-character random suffix.
    Every other attribute is optional and falls back to a secure default.
  EOT
  type = map(object({
    name                          = optional(string)
    resource_group_name           = optional(string)
    location                      = optional(string)
    account_kind                  = optional(string, "StorageV2")
    account_tier                  = optional(string, "Standard")
    replication_type              = optional(string, "LRS")
    access_tier                   = optional(string, "Hot")
    shared_access_key_enabled     = optional(bool, false)
    public_network_access_enabled = optional(bool, true)
    allowed_ip_ranges             = optional(list(string), [])
    allowed_subnet_ids            = optional(list(string), [])
    blob_versioning_enabled       = optional(bool, true)
    soft_delete_retention_days    = optional(number, 7)
    containers                    = optional(list(string), [])
    tags                          = optional(map(string), {})
  }))

  validation {
    condition = alltrue([
      for k, v in var.storage_accounts :
      v.name == null || can(regex("^[a-z0-9]{3,24}$", v.name))
    ])
    error_message = "An explicit name must be 3-24 lowercase letters and numbers."
  }

  validation {
    condition = alltrue([
      for k, v in var.storage_accounts :
      v.name != null || length(replace(lower(k), "/[^a-z0-9]/", "")) >= 1
    ])
    error_message = "A key without an explicit name must contain at least one letter or number."
  }

  validation {
    condition     = alltrue([for v in values(var.storage_accounts) : contains(["Standard", "Premium"], v.account_tier)])
    error_message = "account_tier must be Standard or Premium."
  }

  validation {
    condition = alltrue([
      for v in values(var.storage_accounts) :
      contains(["LRS", "GRS", "RAGRS", "ZRS", "GZRS", "RAGZRS"], v.replication_type)
    ])
    error_message = "replication_type must be one of LRS, GRS, RAGRS, ZRS, GZRS, RAGZRS."
  }

  validation {
    condition = alltrue([
      for v in values(var.storage_accounts) :
      v.soft_delete_retention_days >= 1 && v.soft_delete_retention_days <= 365
    ])
    error_message = "soft_delete_retention_days must be between 1 and 365."
  }
}
