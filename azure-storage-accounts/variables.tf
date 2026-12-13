variable "subscription_id" {
  description = "Azure subscription ID. Leave null to use ARM_SUBSCRIPTION_ID or the az CLI default."
  type        = string
  default     = null
}

variable "location" {
  description = "Azure region for the resource group and the default for accounts."
  type        = string
  default     = "westeurope"
}

variable "resource_group_name" {
  description = "Resource group to create for the accounts."
  type        = string
  default     = "rg-storage-demo"
}

variable "tags" {
  description = "Tags applied to all resources."
  type        = map(string)
  default = {
    project    = "terraform-azure-devops-starter"
    managed_by = "terraform"
  }
}

variable "storage_accounts" {
  description = "Storage accounts to create. See modules/azure-storage-accounts for all attributes."
  type        = any
  default = {
    app = {
      containers = ["data"]
    }
    logs = {
      access_tier = "Cool"
      containers  = ["logs"]
    }
  }
}
