# 🧹 AzureFileshareCleanup_FunctionApp

## 📋 Summary

This project deploys an Azure Function App that automatically cleans up old files from selected Azure File Shares. The function runs once per day at 02:00 and, by default, deletes files whose last-modified time is more than 24 hours old. The cutoff is configurable.

The Function App runs PowerShell 7.6 on a Windows Elastic Premium EP1 plan. It uses a user-assigned managed identity to authenticate requests to the **target** Azure Storage account, and Terraform configures virtual network integration and private endpoints for the Function App and its supporting storage.

> **Warning:** This is a deletion job. Every file older than the configured cutoff in each configured share is eligible for deletion. Test with non-production shares and verify the target account, share names, and cutoff before applying the configuration.

## ⚙️ How it works

1. The timer trigger starts the function daily at 02:00, as configured in `functionapp/NightlyFileCleanup/function.json`.
2. The script obtains a storage access token using the Function App's user-assigned managed identity.
3. It recursively lists files in each configured Azure File Share, handling paginated results.
4. It deletes files whose `Last-Modified` timestamp is earlier than the cutoff. Directories are traversed; the script does not explicitly delete directories.

The default cutoff is 24 hours. Change `cutoff_hours` in the Terraform variables file to use a different age threshold.

## 🏗️ Architecture and access

Terraform provisions the Function App, its Elastic Premium plan, a user-assigned managed identity, a supporting storage account, private endpoints, private DNS zones and virtual network links, and Application Insights. It also creates a subnet for Function App virtual network integration and uses the configured Log Analytics workspace.

The managed identity is assigned **Storage File Data Privileged Contributor** on the target storage account so the function can list and delete files. It also receives data-plane roles on the supporting storage account.

The function's access to the target shares uses managed identity authentication rather than a storage account key. Note that the supporting Function App storage account is configured separately: the Function App settings include a content-share connection string, and shared-key access is enabled for that account. The Function App itself has public network access disabled; the supporting storage account has a firewall and private endpoints configured.

## ✅ Prerequisites

- Terraform CLI and Azure CLI.
- An Azure identity that Terraform and Azure CLI can use, with permissions to create the configured resources, assign roles, configure networking and DNS, and deploy the Function App package.
- Access to the subscriptions and resource groups specified in the Terraform variables, including the network, connectivity, and management resources.
- A virtual network, a private-endpoint subnet, and an address range available for the Function App integration subnet.
- The target storage account and Azure File Shares to clean up.
- A Log Analytics workspace for Application Insights.
- A Terraform state storage account, container, and resource group for the backend configuration.

## 🔧 Configuration

The supplied `terraform-prod.tfvars` and `backend-prod.tfvars` files contain example values and placeholders. Replace them with values for your environment before deploying:

- `terraform-prod.tfvars` configures the Azure region, subscription and tenant IDs, resource groups, network and DNS settings, Log Analytics workspace, target storage account and share names, and cleanup cutoff.
- `backend-prod.tfvars` configures the remote Terraform state backend. The backend storage account and container must already exist.

Keep environment-specific values out of source control. The repository's `.gitignore` excludes Terraform variable files and state files; check your Git status before committing configuration changes.

## ⚠️ Deployment caveats and action items

Review these items before deploying to a production environment:

- **AzureRM partner ID:** `provider.tf` currently contains a sample `partner_id`. Replace it with a valid partner ID if your organization uses one; otherwise remove the setting. The sample value is invalid and causes `terraform validate` to fail.
- **Private DNS zone ownership:** Terraform declares the private DNS zones as resources and also reads them through data sources. Confirm that the configured connectivity subscription and DNS resource group are intended to be managed by this Terraform state. If the zones already exist and are managed elsewhere, coordinate with the DNS owner and either import them into this state or update the configuration to look them up without attempting to create them.
- **DNS link drift:** The virtual network link resource ignores all changes after creation. If the linked VNet or link settings change, Terraform will not reconcile those changes automatically. Review whether that behavior is appropriate for your environment.
- **Supporting storage account access:** The Function App's content-share setting uses a connection string, and shared-key access is enabled on the supporting storage account. Confirm that this is acceptable under your security requirements; if not, evaluate an identity-based alternative and test the Function App content-share configuration before changing it.
- **Cleanup scope:** Start with non-production shares, confirm the target account and share names, and choose a cutoff that won't remove needed files. Confirm your backup, retention, or recovery procedures before enabling scheduled cleanup.

## 🚀 Deployment

Run these commands from the project directory after completing the configuration above and authenticating with Azure CLI:

```bash
az login
terraform init -backend-config=backend-prod.tfvars
terraform validate
terraform plan -var-file=terraform-prod.tfvars
terraform apply -var-file=terraform-prod.tfvars
```

Review the plan carefully, especially the target storage account, file shares, role assignments, and network changes, before applying. Terraform packages the contents of `functionapp/` and deploys the ZIP package using Azure CLI.

## 🔗 Alternative implementations

These related projects address the same Azure File Share cleanup task using different approaches:

- [AzureFileshareCleanup_AccessKey](https://github.com/Handover2AI-byExistence/AzureFileshareCleanup_AccessKey) uses storage account access keys.
- [AzureFileshareCleanup_REST-API](https://github.com/Handover2AI-byExistence/AzureFileshareCleanup_REST-API) uses a REST API-based approach.

This project makes Azure Files REST requests authenticated with a managed identity and provisions the Function App and its supporting Azure infrastructure with Terraform.

## 📁 Directory and file structure

```text
AzureFileshareCleanup_FunctionApp/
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
    ├── profile.ps1
    ├── requirements.psd1
    └── NightlyFileCleanup/
        ├── function.json
        ├── readme.md
        └── run.ps1
```

## 🤝 Contributing

Please read [CONTRIBUTING.md](CONTRIBUTING.md) for contribution guidelines. All contributors are expected to follow the [Code of Conduct](CODE_OF_CONDUCT.md).

## ✍️ Author

Created and maintained by **Handover2AI-byExistence**. If you find this useful, please star the repository or open an issue with suggestions.
