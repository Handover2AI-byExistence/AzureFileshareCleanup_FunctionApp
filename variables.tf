# ---------------------------------------------------------------------------
# Variables (Map these to your existing AVD module variables)
# ---------------------------------------------------------------------------
variable "prefix" {
  type = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type        = string
  description = "Resource group where the cleanup Function App and backend storage will be created"
}

variable "virtual_network_id" {
  type = string
}

variable "virtual_network_name" {
  type = string
}

variable "vnet_resource_group_name" {
  type = string
}

variable "pe_subnet_id" {
  type        = string
  description = "ID of your existing Private Endpoint subnet"
}

variable "outbound_subnet_prefix" {
  type        = string
  description = "Unused /28 CIDR block inside your VNet for Function App outbound integration"
}

variable "hub_dns_zone_rg" {
  type        = string
  description = "Resource group in Hub subscription holding privatelink.* Private DNS Zones"
}

variable "avd_storage_account_id" {
  type        = string
  description = "Resource ID of the storage account hosting the AVD X: drive file share"
}

variable "avd_storage_account_name" {
  type = string
}

variable "avd_file_share_name" {
  type = string
}

variable "cutoff_hours" {
  type    = number
  default = 24
}
