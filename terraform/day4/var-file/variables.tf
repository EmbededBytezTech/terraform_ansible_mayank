variable "resource_group_name" {
  type        = string
  description = "Name of the resource group"
}

variable "location" {
  type        = string
  description = "Azure region for resources"
}

variable "storage_account_name" {
  type        = string
  description = "Globally unique name for the storage account"
}

variable "tier" {
  type        = string
  description = "Storage Tier (Standard/Premium)"
}

variable "replication" {
  type        = string
  description = "Replication type (LRS, GRS, etc.)"
}

variable "environment" {
  type        = string
  description = "Deployment environment tag"
}
