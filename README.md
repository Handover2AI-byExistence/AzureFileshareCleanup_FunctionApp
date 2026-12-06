# AzureFileshareCleanup_FunctionApp


## Summary

Adds a fully private, automated Azure Function App (PowerShell 7.4 on an Elastic Premium EP1 plan) to run a nightly cleanup routine on the AVD Partners Azure File Shares (X: drive), purging files older than 24 hours without relying on storage account access keys or public network exposure.

## Key Changes

---

* **New `modules/cleanup` Module:**
  * **Compute & Identity:** Provisions a User-Assigned Managed Identity (`id-func-xdrivecleanup-*`), an Elastic Premium `EP1` Windows App Service Plan, and a `PowerShell 7.6` Function App (`func-xdrivecleanup-<prefix>-<suffix>`) configured with `public_network_access_enabled = false`, `ip_restriction_default_action = "Deny"`, `WEBSITE_CONTENTOVERVNET = 1`, and VNet-all outbound routing.
  * **Private Networking, Storage & DNS (`dns.tf`, `main.tf`):** Creates the missing Hub Private DNS Zones (`privatelink.queue.core.windows.net`, `privatelink.table.core.windows.net`, and `privatelink.azurewebsites.net`) and links `blob`, `queue`, `table`, and `sites` to the AVD spoke VNet. Provisions a backend utility storage account secured via network rules (`default_action = "Deny"`, `bypass = ["AzureServices", "Metrics", "Logging"]`, and `allow_list_ip`) with private endpoints for `blob`, `file`, `queue`, and `table`, pre-creates the Function App content share (`azurerm_storage_share.func_content_share`) and release container (`function-releases`) via ARM, and adds an inbound `sites` private endpoint for the Function App.
  * **RBAC & Monitoring:** Grants `Storage File Data Privileged Contributor` on the Partners storage account and `Blob`/`Queue`/`Table`/`File` data roles on the backend storage account to the User-Assigned Managed Identity. Connects Application Insights to the existing centralized Log Analytics Workspace in the management subscription.
  * **Automated Private Zip Packaging (`functionapp/`):** Uses `archive_file` and `terraform_data` to package and upload the zero-dependency `NightlyFileCleanup` timer trigger (`0 0 2 * * *` UTC) to private blob storage, mounted over the private endpoint via `WEBSITE_RUN_FROM_PACKAGE` and `WEBSITE_RUN_FROM_PACKAGE_BLOB_MI_RESOURCE_ID` (authenticating via Managed Identity REST tokens and querying Azure Files with `include=Timestamps`).
* **Network Updates (`modules/network`):**
  * Splits the existing `/26` session-host subnet range in Pre-Prod (`100.64.65.0/27`) and Prod (`100.64.68.0/27`) to carve out a dedicated `/27` delegated subnet (`Microsoft.Web/serverFarms`) for Function App outbound VNet integration, ordered via `depends_on` to avoid CIDR overlap during in-place updates.
* **Storage Updates (`modules/storage`):**
  * Updates `azurerm_private_dns_zone_virtual_network_link.filelink` in `afstorage.tf` to use `private_dns_zone_id` for `azurerm` v4.x provider compatibility, and exports Partners storage account outputs in `output.tf`.
* **Root Configuration & Hygiene:**
  * Wires `module "cleanup"` into `main.tf`, targeting the Partners storage account shares (`avd-share` and partner shares).
  * Updates `terraform-pre-prod.tfvars` and `terraform-prod.tfvars`, and ignores `modules/cleanup/builds/` in `.gitignore`.

## Cleanup module directory and file structure
```text
root
├── .gitignore
├── CODE_OF_CONDUCT.md
├── CONTRIBUTING.md
├── LICENSE
├── README.md
├── backend-prod.tfvars
├── data.tf
├── dns.tf
├── locals.tf
├── main.tf
├── monitoring.tf
├── network.tf
├── provider.tf
├── rbac.tf
├── rg.tf
├── terraform-prod.tfvars
├── variables.tf
└── functionapp/
    ├── host.json
    ├── requirements.psd1
    ├── profile.ps1
    └── NightlyFileCleanup/
        ├── function.json
        ├── README.md
        └── run.ps1
```
---

## 🤝 Contributing
Please read [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines on how to contribute.  
We expect all contributors to follow our [Code of Conduct](CODE_OF_CONDUCT.md).

---

## ✍️ Author
Created and maintained by **Handover2AI-byExistence**.   
If you find this useful, feel free to star ⭐ the repo or open issues for improvements.

---
