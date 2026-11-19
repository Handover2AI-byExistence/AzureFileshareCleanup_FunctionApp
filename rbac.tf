# ---------------------------------------------------------------------------
# RBAC Role Assignments (Backend Storage + Production AVD File Share)
# ---------------------------------------------------------------------------
resource "azurerm_role_assignment" "backend_blob_owner" {
  scope                = azurerm_storage_account.func_backend.id
  role_definition_name = "Storage Blob Data Owner"
  principal_id         = azurerm_user_assigned_identity.func_uami.principal_id
}

resource "azurerm_role_assignment" "backend_queue_contrib" {
  scope                = azurerm_storage_account.func_backend.id
  role_definition_name = "Storage Queue Data Contributor"
  principal_id         = azurerm_user_assigned_identity.func_uami.principal_id
}

resource "azurerm_role_assignment" "backend_table_contrib" {
  scope                = azurerm_storage_account.func_backend.id
  role_definition_name = "Storage Table Data Contributor"
  principal_id         = azurerm_user_assigned_identity.func_uami.principal_id
}
resource "azurerm_role_assignment" "avd_file_priv_contrib" {
  scope                = data.azurerm_storage_account.avd_storage.id
  role_definition_name = "Storage File Data Privileged Contributor"
  principal_id         = azurerm_user_assigned_identity.func_uami.principal_id
}
