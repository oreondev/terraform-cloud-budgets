terraform {
  required_version = ">= 1.5"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 5.0"
    }
  }
}

provider "google" {
  project = "ops-monitoring"
}

module "budget" {
  source             = "../../modules/gcp"
  name               = "platform-prod"
  billing_account    = "012345-6789AB-CDEF01"
  project_numbers    = ["123456789012"]
  monitoring_project = "ops-monitoring"
  monthly_limit      = 2500
  emails             = ["cloud-bills@example.com"]
}

output "budget_name" {
  value = module.budget.budget_name
}
