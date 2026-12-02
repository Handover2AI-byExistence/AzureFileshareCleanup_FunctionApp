locals {
  storage_name_func    = substr(replace("stfuncfileshare${var.prefix}${var.location_short}", "-", ""), 0, 24)
  storage_subresources = toset(["blob", "file", "queue", "table"])

  dns_zones = {
    blob  = "privatelink.blob.core.windows.net"
    file  = "privatelink.file.core.windows.net"
    queue = "privatelink.queue.core.windows.net"
    table = "privatelink.table.core.windows.net"
    sites = "privatelink.azurewebsites.net"
  }

  lower_case_tags = { for k, v in var.tags : k => lower(v) }
  upper_case_tags = { for k, v in var.tags : k => upper(v) }
}
