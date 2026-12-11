terraform {
  required_version = ">= 1.10.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.16"
    }
    azuread = {
      source  = "hashicorp/azuread"
      version = "~> 3.10"
    }
  }

  # Partial configuration: pass -backend-config=backend.hcl (see backend.hcl.example).
  backend "azurerm" {
    key              = "azure-security-baseline.tfstate"
    use_azuread_auth = true
  }
}
