module "storage" {
  source = "../../storage"

  resource_group_name  = var.resource_group_name
  location             = var.location
  storage_account_name = var.storage_account_name
  tier                 = var.tier
  replication          = var.replication
  environment          = var.environment
}