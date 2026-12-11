# One-time setup: storage account + container for the main stack's Terraform
# state. Uses local state (bootstrap/terraform.tfstate, git-ignored).
# Shared keys are disabled; Terraform reaches state with Entra ID (RBAC) only.
terraform {
  required_version = ">= 1.10.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.16"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.7"
    }
  }
}

variable "subscription_id" {
  description = "Azure subscription ID."
  type        = string
}

variable "location" {
  description = "Region (match the main stack's allowed location)."
  type        = string
  default     = "eastus2"
}

provider "azurerm" {
  features {}

  subscription_id     = var.subscription_id
  storage_use_azuread = true
}

data "azurerm_client_config" "current" {}

resource "azurerm_resource_group" "state" {
  name     = "tfstate-rg"
  location = var.location
}

resource "random_string" "suffix" {
  length  = 6
  upper   = false
  special = false
}

resource "azurerm_storage_account" "state" {
  #checkov:skip=CKV_AZURE_33:Queue logging doesn't apply; the queue service is unused.
  #checkov:skip=CKV_AZURE_59:Public endpoint is needed from the home lab; shared keys are off and access is Entra ID RBAC only.
  #checkov:skip=CKV_AZURE_206:LRS is the cheapest tier; state is versioned and reproducible from code.
  #checkov:skip=CKV2_AZURE_1:Customer-managed keys need a paid Key Vault key; Microsoft-managed encryption is used.
  #checkov:skip=CKV2_AZURE_33:Private endpoints cost money and need a VNet; access is Entra ID RBAC only.
  #checkov:skip=CKV2_AZURE_40:Shared keys are already disabled (shared_access_key_enabled = false).
  #checkov:skip=CKV2_AZURE_41:No SAS tokens are used (shared keys disabled).
  name                            = "tfstate${random_string.suffix.result}"
  resource_group_name             = azurerm_resource_group.state.name
  location                        = azurerm_resource_group.state.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  min_tls_version                 = "TLS1_2"
  https_traffic_only_enabled      = true
  allow_nested_items_to_be_public = false
  shared_access_key_enabled       = false
  default_to_oauth_authentication = true

  blob_properties {
    versioning_enabled = true

    delete_retention_policy {
      days = 7
    }

    container_delete_retention_policy {
      days = 7
    }
  }
}

resource "azurerm_storage_container" "state" {
  #checkov:skip=CKV2_AZURE_21:Blob read logging would need a Log Analytics or storage sink; out of lab scope.
  name                  = "tfstate"
  storage_account_id    = azurerm_storage_account.state.id
  container_access_type = "private"
}

# Lets the signed-in user read and write state blobs with Entra ID.
resource "azurerm_role_assignment" "state_writer" {
  scope                = azurerm_storage_account.state.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = data.azurerm_client_config.current.object_id
}

output "backend_config" {
  description = "Put these in backend.hcl."
  value = {
    resource_group_name  = azurerm_resource_group.state.name
    storage_account_name = azurerm_storage_account.state.name
    container_name       = azurerm_storage_container.state.name
  }
}
