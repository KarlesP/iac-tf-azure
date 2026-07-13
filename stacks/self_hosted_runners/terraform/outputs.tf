//Storage Account and Blob Container Outputs
output "storage_account_id" {
  value = module.storageaccount.storage_account_id
}

output "storage_account_name" {
  value = module.storageaccount.storage_account_name
}

output "primary_blob_endpoint" {
  value = module.storageaccount.primary_blob_endpoint
}

output "blobcontainer_id" {
  value = module.blobcontainer.container_id
}

output "blobcontainer_name" {
  value = module.blobcontainer.container_name
}

output "blobcontainer_connection_string" {
  sensitive = true
  value = module.blobcontainer.container_connection_string
}