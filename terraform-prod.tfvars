# Baseline Objects
location       = "westeurope"                                 # Change to your Azure region
location_short = "euw"                                        # Azure location short
prefix         = "str"                                        # Change to your prefix 4 characters (letters and numbers only)

# Subscription & Tenant Objects
spoke_subscription_id         = "Fill the value here"         # Subscription where AVD resources will be deployed
hub_subscription_id           = "Fill the value here"         # Subscription where hub resources are deployed (If you are using a single subscription for hub and spoke, use the same subscription id as spoke_subscription_id)
identity_subscription_id      = "Fill the value here"         # Subscription where identity resources are deployed (If you are using a single subscription for hub and spoke, use the same subscription id as spoke_subscription_id)
connectivity_subscription_id  = "Fill the value here"         # Subscription where connectivity resources are deployed (If you are using a single subscription for hub and spoke, use the same subscription id as spoke_subscription_id)
management_subscription_id    = "Fill the value here"         # Subscription where management resources are deployed (If you are using a single subscription for hub and spoke, use the same subscription id as spoke_subscription_id)
tenant_id                     = "Fill the value here"         # Tenant ID

# Resource Group Objects
rg_cleanup = "cleanup"                                        # Name of the Resource group for function app and other integrated objects
rg_network = "Fill the value here"                            # Resource group of VNet, where a dedicated subnet for function app will be created

# Network Objects
virtual_network_id = "Fill the value here"                    # Resource ID of the VNet, where dedicated subnet for function app can be created, where private DNS zones will be linked
pesubnet_id        = "Fill in the value here"                 # Resource ID of the private endpoint subnet, where function app private endpoints will be created
func_subnet_range  = ["Fill the value here"]                  # IP range for dedicated subnet of function app
func_snet          = "snet-[Fill the value here]"             # Name for dedicated subnet of function app
allow_list_ip      = ["Fill the value here", "..."]           # You can add your IP address to allowlist

# DNS Objects
dns_zone_rg = "Fill the value here"                           # Private DNS zones resource group name

# Monitoring Objects
log_analytics_workspace_name = "Fill the value here"          # Name of Log analytics workspace
log_analytics_workspace_rg   = "Fill the value here"          # Name of Resource group that contains Log analytics workspace

# Target Objects
target_storage_account_id   = "Fill the value here"           # Resource ID of the target storage account (where is to be performed)"
target_storage_account_name = "Fill the value here"           # Name of the target storage account (where cleanup is to be performed)
target_file_share_names     = ["Fill the value(s) here"]      # Names of the target file share (where cleanup is to be performed)
cutoff_hours                = 24                              # Delete files not modified within this many hours
