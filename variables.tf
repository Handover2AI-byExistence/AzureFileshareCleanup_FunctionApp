variable "location" {
  type        = string
  description = "Azure region where cleanup resources will be deployed"
}

variable "location_short" {
  description = "Location of the resource group."
}

variable "prefix" {
  type        = string
  description = "Prefix of the name under 5 characters"
  validation {
    condition     = length(var.prefix) < 5 && lower(var.prefix) == var.prefix
    error_message = "The prefix value must be lowercase and < 4 chars."
  }
}

variable "allow_list_ip" {
  type        = list(string)
  description = "List of allowed IP Addresses"
}

variable "hub_subscription_id" {
  type        = string
  description = "Hub Subscription id"
}

variable "spoke_subscription_id" {
  type        = string
  description = "Spoke Subscription id"
}

variable "identity_subscription_id" {
  type        = string
  description = "identity Subscription id"
}

variable "connectivity_subscription_id" {
  type        = string
  description = "Connectivity Subscription id"
}

variable "management_subscription_id" {
  type        = string
  description = "Management Subscription id"
}

variable "rg_cleanup" {
  type        = string
  description = "Name of the Resource group in which to deploy cleanup resources"
}

variable "rg_network" {
  type        = string
  description = "Name of the Resource group in which to deploy function app private endpoints"
}

variable "dns_zone_rg" {
  description = "The resource group for the DNS zone"
}

variable "log_analytics_workspace_name" {
  type        = string
  description = "The name of the Log Analytics workspace"
}

variable "log_analytics_workspace_rg" {
  type        = string
  description = "The resource group of the Log Analytics workspace"
}

variable "virtual_network_id" {
  type        = string
  description = "Resource ID of the AVD Spoke Virtual Network"
}

variable "pesubnet_id" {
  type        = string
  description = "Resource ID of the Private Endpoint subnet"
}

variable "func_subnet_range" {
  type        = list(string)
  description = "Address range for Function App outbound integration subnet"
}

variable "func_snet" {
  type        = string
  description = "Name of Function App outbound integration subnet"
}

variable "tags" {
  type        = map(string)
  description = "Specify tags to add to \"core\" resources."
  default = {
    Confidentiality = "<Confidentiality level>"              # To be filled
    CreatedBy       = "<Email address>"                      # To be filled
    CreatedWith     = "Terraform"                            # To be filled
    #Environment    = "<DEV> or <PROD>"                      # To be filled
    ManagedBy       = "<Email address>"                      # To be filled
    TaggingVersion  = "<v*.*>"                               # To be filled
  }
}

variable "tenant_id" {
  type        = string
  description = "Tenant id"
}

variable "target_storage_account_id" {
  type        = string
  description = "Resource ID of the target storage account (where cleanup is to be performed)"
}

variable "target_storage_account_name" {
  type        = string
  description = "Name of the target storage account (where cleanup is to be performed)"
}

variable "target_file_share_names" {
  type        = list(string)
  description = "Names of the target file share (where cleanup is to be performed)
}

variable "cutoff_hours" {
  type        = number
  default     = 24
  description = "Delete files not modified within this many hours"
}
