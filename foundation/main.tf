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
    key              = "foundation.tfstate"
    use_azuread_auth = true
  }
}

provider "azurerm" {
  features {}
  storage_use_azuread = true
}

variable "location" {
  type    = string
  default = "japaneast"
}

resource "azurerm_resource_group" "workbench" {
  name     = "rg-workbench"
  location = var.location
}
