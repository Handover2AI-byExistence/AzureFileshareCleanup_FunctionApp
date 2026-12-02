variable "location" {
  type        = string
  description = "Azure region where cleanup resources will be deployed"
}

variable "location_short" {
  description = "Location of the resource group."
}

variable "prefix" {
  type = string
}

variable "rg_cleanup" {
  type        = string
  description = "Name of the Resource group in which to deploy cleanup resources"
}

variable "hub_dns_zone_rg" {
  description = "The resource group for the hub DNS zone"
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

variable "funcsubnet_id" {
  type        = string
  description = "Resource ID of the delegated Function App outbound integration subnet"
}

variable "tags" {
  type        = map(string)
  description = "Specify tags to add to \"core\" resources."
  default = {
    Confidentiality = "<Confidentiality level>"              # To be filled
    CreatedBy       = "<Email address>"                      # To be filled
    CreatedWith     = "Terraform"                            # To be filled
    #Environment     = "<DEV> or <PROD>"                     # To be filled 
    ManagedBy = "<Email address>"                            # To be filled
    TaggingVersion = "<v*.*>"                                # To be filled
  }
}

variable "partners_storage_account_id" {
  type        = string
  description = "Resource ID of the partners AVD storage account"
}

variable "partners_storage_account_name" {
  type        = string
  description = "Name of the partners AVD storage account"
}

variable "partners_file_share_names" {
  type        = list(string)
  description = "Names of the partners Azure File Shares (X: drive)"
}

variable "cutoff_hours" {
  type        = number
  default     = 24
  description = "Delete files not modified within this many hours"
}
