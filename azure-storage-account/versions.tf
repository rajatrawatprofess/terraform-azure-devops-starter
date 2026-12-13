terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "azurerm" {
  features {}

  # Uses the subscription from `az login` unless ARM_SUBSCRIPTION_ID is set.
  subscription_id = var.subscription_id

  # Use Entra ID (Azure AD) auth for the data plane instead of access keys.
  storage_use_azuread = true
}
