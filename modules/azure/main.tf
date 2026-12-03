terraform {
  required_version = ">= 1.5"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 3.70"
    }
  }
}

# A monthly consumption budget on a subscription with email alerts at each threshold,
# on actual and forecasted spend. Optionally also an action group for other channels.

resource "azurerm_monitor_action_group" "this" {
  count               = var.create_action_group ? 1 : 0
  name                = "${var.name}-budget-alerts"
  resource_group_name = var.action_group_resource_group_name
  short_name          = substr(replace(var.name, "-", ""), 0, 12)

  dynamic "email_receiver" {
    for_each = toset(var.emails)
    content {
      name          = replace(email_receiver.value, "/[^a-zA-Z0-9]/", "-")
      email_address = email_receiver.value
    }
  }
  tags = var.tags
}

resource "azurerm_consumption_budget_subscription" "this" {
  name            = var.name
  subscription_id = "/subscriptions/${var.subscription_id}"
  amount          = var.monthly_limit
  time_grain      = "Monthly"

  time_period {
    start_date = var.start_date
    end_date   = var.end_date
  }

  dynamic "notification" {
    for_each = toset([for t in var.actual_thresholds : tostring(t)])
    content {
      enabled        = true
      threshold      = tonumber(notification.value)
      operator       = "GreaterThan"
      threshold_type = "Actual"
      contact_emails = var.emails
      contact_groups = var.create_action_group ? [azurerm_monitor_action_group.this[0].id] : []
    }
  }

  dynamic "notification" {
    for_each = toset([for t in var.forecast_thresholds : tostring(t)])
    content {
      enabled        = true
      threshold      = tonumber(notification.value)
      operator       = "GreaterThan"
      threshold_type = "Forecasted"
      contact_emails = var.emails
      contact_groups = var.create_action_group ? [azurerm_monitor_action_group.this[0].id] : []
    }
  }
}

output "budget_id" {
  value = azurerm_consumption_budget_subscription.this.id
}

output "action_group_id" {
  value = var.create_action_group ? azurerm_monitor_action_group.this[0].id : null
}
