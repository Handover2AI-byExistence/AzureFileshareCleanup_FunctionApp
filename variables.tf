# ---------------------------------------------------------------------------
# Variables (Adjust defaults or pass from your existing AVD Terraform vars)
# ---------------------------------------------------------------------------
variable "location" {
  type    = string
  default = "westeurope"
}

variable "cleanup_rg_name" {
  type    = string
  default = "rg-avd-xdrive-euw-cleanup"
}

variable "vnet_rg_name" {
  type    = string
  default = "rg-avd-network-euw" # Update to your VNet Resource Group
}

variable "vnet_name" {
  type    = string
  default = "vnet-avd-migration-euw-001"
}

variable "pe_subnet_name" {
  type    = string
  default = "pesnet-avd-migration-euw-001"
}

variable "outbound_subnet_prefix" {
  type    = string
  default = "100.65.24.64/28"
}

variable "avd_storage_rg_name" {
  type    = string
  default = "rg-avd-storage-euw" # Update to your AVD Storage Resource Group
}

variable "avd_storage_account_name" {
  type    = string
  default = "stdavdxdrivecleanup"
}

variable "avd_file_share_name" {
  type    = string
  default = "avd-share"
}
