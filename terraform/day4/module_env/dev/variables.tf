variable "resource_group_name" { type = string }
variable "location"            { type = string }
variable "storage_account_name" { type = string }
variable "tier"                { type = string }
variable "replication"         { type = string }
# variable "environment"  
#        { 
#         type = string
#          }
variable "environment" {
  type        = string
#   description = "Deployment environment tag"
}