# 1. Define the Provider
terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "2.4.0"
    }
  }
}

# 2. Configure the Resource
resource "local_file" "hello_world" {
  filename = "hello_terraform.txt"
  content  = "**************"
}