terraform {
  required_version = ">= 1.10, < 2.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.16"
    }
  }
  backend "azurerm" {
    container_name   = "tfstate"
    key              = "databricks.tfstate"
    use_azuread_auth = true
  }
}

provider "azurerm" {
  features {}
  storage_use_azuread = true
}

data "azurerm_resource_group" "workbench" {
  name = "rg-workbench"
}

resource "azurerm_databricks_workspace" "workbench" {
  name                = "dbw-workbench"
  resource_group_name = data.azurerm_resource_group.workbench.name
  location            = data.azurerm_resource_group.workbench.location
  sku                 = "premium"

  custom_parameters {
    no_public_ip = true
  }
}

output "workspace_url" {
  value = "https://${azurerm_databricks_workspace.workbench.workspace_url}"
}
