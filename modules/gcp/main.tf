terraform {
  required_version = ">= 1.5"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 5.0"
    }
  }
}

# A billing budget for one or more projects with email notification channels and alerts at
# each threshold, on current and forecasted spend. Needs the Cloud Billing Budget API enabled
# on the project that runs Terraform, and roles/billing.costsManager on the billing account.

resource "google_monitoring_notification_channel" "email" {
  for_each     = toset(var.emails)
  project      = var.monitoring_project
  display_name = "Budget alerts: ${each.value}"
  type         = "email"
  labels = {
    email_address = each.value
  }
}

resource "google_billing_budget" "this" {
  billing_account = var.billing_account
  display_name    = var.name

  budget_filter {
    projects               = [for n in var.project_numbers : "projects/${n}"]
    credit_types_treatment = var.credit_types_treatment
  }

  amount {
    specified_amount {
      currency_code = var.currency_code
      units         = tostring(var.monthly_limit)
    }
  }

  dynamic "threshold_rules" {
    for_each = toset([for t in var.actual_thresholds : tostring(t)])
    content {
      threshold_percent = tonumber(threshold_rules.value) / 100
      spend_basis       = "CURRENT_SPEND"
    }
  }

  dynamic "threshold_rules" {
    for_each = toset([for t in var.forecast_thresholds : tostring(t)])
    content {
      threshold_percent = tonumber(threshold_rules.value) / 100
      spend_basis       = "FORECASTED_SPEND"
    }
  }

  all_updates_rule {
    monitoring_notification_channels = [for c in google_monitoring_notification_channel.email : c.id]
    pubsub_topic                     = var.pubsub_topic
    disable_default_iam_recipients   = var.disable_default_iam_recipients
  }
}

output "budget_name" {
  value = google_billing_budget.this.name
}

output "notification_channel_ids" {
  value = [for c in google_monitoring_notification_channel.email : c.id]
}
