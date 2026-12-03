
location       = "westeurope" # change to your Azure region
location_short = "euw"        # azure location short
prefix         = "str"        # change to your prefix 4 characters (letters and numbers only)


allow_list_ip = ["62.163.191.72", "62.140.135.24"] # optional for access to browswer resources with private endpoint you can add your IP address to allowlist
white_list_ip = ["0.0.0.0"]                        # optional for access to browswer resources with private endpoint you can add your IP address to allowlist

hub_vnet            = "mg-vz-hub-westeurope"       # hub connectivity vnet name 
hub_connectivity_rg = "mg-vz-connectivity"         # hub connectivity subscription network resource group


spoke_subscription_id         = "Fill the value here" # subscription where AVD resources will be deployed
hub_subscription_id           = "Fill the value here" # subscription where hub resources are deployed (If you are using a single subscription for hub and spoke, use the same subscription id as spoke_subscription_id)
identity_subscription_id      = "Fill the value here" # subscription where identity resources are deployed (If you are using a single subscription for hub and spoke, use the same subscription id as spoke_subscription_id)
connectivity_subscription_id  = "Fill the value here" # subscription where connectivity resources are deployed (If you are using a single subscription for hub and spoke, use the same subscription id as spoke_subscription_id)
management_subscription_id    = "Fill the value here" # subscription where management resources are deployed (If you are using a single subscription for hub and spoke, use the same subscription id as spoke_subscription_id)

principal_id      = "Fill the value here"
tenant_id         = "Fill the value here"


# Needed
virtual_network_id = "Fill the value here"          # Id of the VNet, where dedicated subnet for function app can be created, where private DNS zones will be linked
pesubnet_id        = "Fill in the value here"       # Id of the private endpoint subnet, where function app private endpoints will be created
func_subnet_range  = ["Fill the value here"]        # IP range for dedicated subnet of function app
func_snet          = "snet-[Fill the value here]"   # Name for dedicated subnet of function app
rg_network         = "Fill the value here"          # Resource group of VNet, where dedicated subnet for function app can be created
rg_cleanup         = "cleanup"                      # rg-avd-<azure Region>-<prefix>-cleanup
rg_stor            = "storage"   
dns_zone_rg        = "Fill the value here"          # Private DNS zones resource group name

# Monitoring Objects
log_analytics_workspace_name = "mg-vz-la"
log_analytics_workspace_rg   = "mg-vz-mgmt"

subnet_id          = ""
