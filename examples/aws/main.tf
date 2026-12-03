terraform {
  required_version = ">= 1.5"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1" # AWS Budgets is a global service; any region works
}

module "budget" {
  source        = "../../modules/aws"
  name          = "platform-prod"
  monthly_limit = 4000
  emails        = ["cloud-bills@example.com"]

  # Optional: scope to one linked account or a tag
  # cost_filters = { LinkedAccount = ["123456789012"] }
  # cost_filters = { TagKeyValue = ["user:team$platform"] }
}

output "sns_topic_arn" {
  value = module.budget.sns_topic_arn
}
