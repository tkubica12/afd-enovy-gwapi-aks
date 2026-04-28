terraform {
  required_version = ">= 1.5.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}

resource "azurerm_resource_group" "main" {
  name     = "rg-afd-envoy-gwapi-aks"
  location = "swedencentral"
}

data "azurerm_dns_zone" "tomasdemo" {
  name                = "tomasdemo.org"
  resource_group_name = "rg-base"
}

data "azurerm_dns_zone" "tomasonline" {
  name                = "tomasonline.net"
  resource_group_name = "rg-base"
}
