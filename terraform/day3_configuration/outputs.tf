output "storage_account_id" {
  value       = azurerm_storage_account.example.id
  description = "The ID of the storage account created."
}

output "primary_access_key" {
  value       = azurerm_storage_account.example.primary_access_key
  description = "The primary access key for the storage account."
  sensitive   = true
}

output "primary_blob_endpoint" {
  value       = azurerm_storage_account.example.primary_blob_endpoint
  description = "The endpoint used for connecting to the blob service."
}