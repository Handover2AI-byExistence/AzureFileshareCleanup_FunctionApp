
location       = "westeurope" # change to your Azure region
location_short = "euw"        # azure location short
prefix         = "str"        # change to your prefix 4 characters (letters and numbers only)

vnet_range        = ["100.64.68.0/25"]  # change to your cidr for the shs spoke vnet to be created
subnet_range      = ["100.64.68.0/27"]  # change to your cidr for the shs spoke subnet to be created
func_subnet_range = ["100.64.68.32/27"] # change to your cidr for the functionapp spoke subnet to be created
pesubnet_range    = ["100.64.68.64/26"] # change to your cider for shs spoke private endpoint subnet to be created

dns_servers = ["100.64.72.4", "100.64.72.5"] # optional if you want to use your own DNS servers
next_hop_ip = "100.64.69.132"                # next hop ip address for route table


allow_list_ip = ["62.163.191.72", "62.140.135.24"] # optional for access to browswer resources with private endpoint you can add your IP address to allowlist
white_list_ip = ["0.0.0.0"]                        # optional for access to browswer resources with private endpoint you can add your IP address to allowlist

hub_vnet            = "mg-vz-hub-westeurope"       # hub connectivity vnet name 
hub_connectivity_rg = "mg-vz-connectivity"         # hub connectivity subscription network resource group
hub_dns_zone_rg     = "rg-private-dns-prd-euw-001" # private DNS zones resource group name

spoke_subscription_id         = "Fill the value here" # subscription where AVD resources will be deployed
hub_subscription_id           = "Fill the value here" # subscription where hub resources are deployed (If you are using a single subscription for hub and spoke, use the same subscription id as spoke_subscription_id)
identity_subscription_id      = "Fill the value here" # subscription where identity resources are deployed (If you are using a single subscription for hub and spoke, use the same subscription id as spoke_subscription_id)
connectivity_subscription_id  = "Fill the value here" # subscription where connectivity resources are deployed (If you are using a single subscription for hub and spoke, use the same subscription id as spoke_subscription_id)
management_subscription_id    = "Fill the value here" # subscription where management resources are deployed (If you are using a single subscription for hub and spoke, use the same subscription id as spoke_subscription_id)

principal_id      = "Fill the value here"
tenant_id         = "Fill the value here"

# Network Objects
vnet      = "vnet-shs"      #vnet-shs-<azure region>-<prefix>-<nnn> Virtual Network
snet      = "snet-shs"      #snet-shs-<azure region>-<prefix>-<nnn> Subnet
func_snet = "snet-shs-func" #snet-shs-func-<azure region>-<prefix>-<nnn> Function App Subnet"
pesnet    = "pesnet-shs"    #snet-shs-<azure region>-<prefix>-<nnn> Private Endpoint Subnet

# Resource Groups
rg_network     = "network"          #rg-avd-<azure Region>-<prefix>-network
rg_stor        = "storage"          #rg-avd-<azure Region>-<prefix>-storage
rg_cleanup     = "cleanup"          #rg-avd-<azure Region>-<prefix>-cleanup

# Monitoring Objects
log_analytics_workspace_name = "mg-vz-la"
log_analytics_workspace_rg   = "mg-vz-mgmt"

#needed 
virtual_network_id = ""
subnet_id          = ""
pesubnet_id        = ""

}

