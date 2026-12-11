terraform {
  required_version = ">= 1.10.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.16"
    }
  }

  # Partial configuration: pass -backend-config=backend.hcl (see backend.hcl.example).
  backend "azurerm" {
    key              = "azure-security-baseline.tfstate"
    use_azuread_auth = true
  }
}
