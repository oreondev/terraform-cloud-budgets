terraform {
  required_version = ">= 1.5"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

# One monthly cost budget with alerts at each threshold, delivered by email and an SNS topic
# (so you can also route to Slack, PagerDuty or a Lambda).

# Encryption is optional because the publishing AWS service must be allowed to
# use the key, which only a customer managed key can grant. Set sns_kms_key_id.
#trivy:ignore:AWS-0095
resource "aws_sns_topic" "this" {
  name              = "${var.name}-budget-alerts"
  kms_master_key_id = var.sns_kms_key_id
  tags              = var.tags
}

data "aws_iam_policy_document" "sns" {
  statement {
    sid     = "AllowBudgetsToPublish"
    actions = ["SNS:Publish"]
    principals {
      type        = "Service"
      identifiers = ["budgets.amazonaws.com"]
    }
    resources = [aws_sns_topic.this.arn]
  }
}

resource "aws_sns_topic_policy" "this" {
  arn    = aws_sns_topic.this.arn
  policy = data.aws_iam_policy_document.sns.json
}

resource "aws_sns_topic_subscription" "email" {
  for_each  = toset(var.emails)
  topic_arn = aws_sns_topic.this.arn
  protocol  = "email"
  endpoint  = each.value
}

resource "aws_budgets_budget" "this" {
  name         = var.name
  budget_type  = "COST"
  limit_amount = tostring(var.monthly_limit)
  limit_unit   = var.currency
  time_unit    = "MONTHLY"

  dynamic "cost_filter" {
    for_each = var.cost_filters
    content {
      name   = cost_filter.key
      values = cost_filter.value
    }
  }

  # Alerts on actual spend
  dynamic "notification" {
    for_each = toset([for t in var.actual_thresholds : tostring(t)])
    content {
      comparison_operator        = "GREATER_THAN"
      threshold                  = tonumber(notification.value)
      threshold_type             = "PERCENTAGE"
      notification_type          = "ACTUAL"
      subscriber_email_addresses = var.emails
      subscriber_sns_topic_arns  = [aws_sns_topic.this.arn]
    }
  }

  # Alerts on forecast (AWS needs a few weeks of history before forecasts fire)
  dynamic "notification" {
    for_each = toset([for t in var.forecast_thresholds : tostring(t)])
    content {
      comparison_operator        = "GREATER_THAN"
      threshold                  = tonumber(notification.value)
      threshold_type             = "PERCENTAGE"
      notification_type          = "FORECASTED"
      subscriber_email_addresses = var.emails
      subscriber_sns_topic_arns  = [aws_sns_topic.this.arn]
    }
  }

  tags = var.tags
}

output "budget_name" {
  value = aws_budgets_budget.this.name
}

output "sns_topic_arn" {
  description = "Subscribe Slack/PagerDuty/Lambda here."
  value       = aws_sns_topic.this.arn
}
