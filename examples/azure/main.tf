terraform {
  required_version = ">= 1.5"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 3.70"
    }
  }
}

provider "azurerm" {
  features {}
}

module "budget" {
  source          = "../../modules/azure"
  name            = "platform-prod"
  subscription_id = "00000000-0000-0000-0000-000000000000"
  monthly_limit   = 3000
  start_date      = "2026-11-01T00:00:00Z"
  emails          = ["cloud-bills@example.com"]
}

output "budget_id" {
  value = module.budget.budget_id
}
