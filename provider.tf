terraform {
  required_providers {
    azurerm = {
      source = "hashicorp/azurerm"
      version = ">=3.70.0"
    }
    azuread = {
      source = "hashicorp/azuread"
    }
    random = {
      source = "hashicorp/random"
    }
    local = {
      source = "hashicorp/local"
    }
    azapi = {
      source = "Azure/azapi"
    }
    time = {
      source = "hashicorp/time"
    }
    archive = {
      source = "hashicorp/archive"
    }
  }
  backend "azurerm" {
    # backend variables configured in tfvars file
  }
}

provider "azurerm" {
  partner_id = "89c34512-adsd-124d-b558-6fa65ghvv1a2"            # Sample value here. Change it according to your requirement.
  features {
    key_vault {
      purge_soft_deleted_secrets_on_destroy      = false
      purge_soft_deleted_certificates_on_destroy = false
      purge_soft_deleted_keys_on_destroy         = false
      recover_soft_deleted_key_vaults            = true
      recover_soft_deleted_secrets               = true
      recover_soft_deleted_certificates          = true
      recover_soft_deleted_keys                  = true
    }
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
  }

  resource_provider_registrations = "none"
  tenant_id                       = var.tenant_id
  subscription_id                 = var.spoke_subscription_id
}

provider "azurerm" {
  features {}
  alias           = "hub"
  subscription_id = var.hub_subscription_id
  tenant_id       = var.tenant_id
}

provider "azurerm" {
  features {}
  alias           = "spoke"
  subscription_id = var.spoke_subscription_id
  tenant_id       = var.tenant_id
}

provider "azurerm" {
  features {}
  alias           = "connectivity"
  subscription_id = var.connectivity_subscription_id
  tenant_id       = var.tenant_id
}

provider "azurerm" {
  features {}
  alias           = "identity"
  subscription_id = var.identity_subscription_id
  tenant_id       = var.tenant_id
}

provider "azurerm" {
  features {}
  alias           = "management"
  subscription_id = var.management_subscription_id
  tenant_id       = var.tenant_id
}
