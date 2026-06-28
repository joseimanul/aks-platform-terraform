# Remote backend using Azure Blob Storage.
# Uncomment and fill in the values below to enable remote state.
# The storage account and container must already exist before running terraform init.
#
# terraform {
#   backend "azurerm" {
#     resource_group_name  = "rg-tfstate"
#     storage_account_name = "sttfstatelab"
#     container_name       = "tfstate"
#     key                  = "aks-infra-lab/dev.tfstate"
#   }
# }
#
# When the backend block is absent Terraform uses the local filesystem (terraform.tfstate).
# That is fine for a personal lab where state does not need to be shared.
