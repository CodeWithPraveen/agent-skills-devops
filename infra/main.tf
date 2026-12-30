terraform {
  required_version = ">= 1.9"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.16"
    }
  }
}

provider "azurerm" {
  features {}
  resource_provider_registrations = "none"
}

resource "azurerm_resource_group" "forecast" {
  name     = "rg-brezyweather-forecast-dev"
  location = "eastus2"

  tags = {
    environment = "dev"
    owner       = "platform-team"
    cost-center = "cc-4410"
  }
}

resource "azurerm_storage_account" "forecast" {
  name                     = "stbwforecastdev"
  resource_group_name      = azurerm_resource_group.forecast.name
  location                 = azurerm_resource_group.forecast.location
  account_tier             = "Standard"
  account_replication_type = "LRS"

  allow_nested_items_to_be_public = true

  tags = {
    environment = "dev"
    owner       = "platform-team"
  }
}
