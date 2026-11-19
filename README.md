# AzureFileshareCleanup_FunctionApp


## Storage module directory and file structure
```text
modules/storage/
├── afstorage.tf
├── customdns.tf
├── data.tf
├── locals.tf
├── output.tf
├── provider.tf
├── rbac.tf
├── rg.tf
├── variables.tf
└── functionapp/
    ├── host.json
    ├── requirements.psd1      # Keep 'Az' commented out
    ├── profile.ps1            # Empty file
    └── NightlyFileCleanup/
        ├── function.json      # Schedule set to "0 0 2 * * *"
        ├── readme.md
        ├── run.ps1            # Reads $env:TARGET_STORAGE_ACCOUNT, $env:UAMI_CLIENT_ID, etc.
