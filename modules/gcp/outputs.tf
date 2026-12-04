output "budget_name" {
  value = google_billing_budget.this.name
}

output "notification_channel_ids" {
  value = [for c in google_monitoring_notification_channel.email : c.id]
}
