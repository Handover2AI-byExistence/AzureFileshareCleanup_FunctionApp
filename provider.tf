# ---------------------------------------------------------------------------
# Provider Requirement
# ---------------------------------------------------------------------------
terraform {
  required_providers {
    azurerm = {
      source                = "hashicorp/azurerm"
      configuration_aliases = [azurerm.hub]
    }
    archive = {
      source = "hashicorp/archive"
    }
  }
}
