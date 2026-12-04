output "budget_name" {
  value = aws_budgets_budget.this.name
}

output "sns_topic_arn" {
  description = "Subscribe Slack/PagerDuty/Lambda here."
  value       = aws_sns_topic.this.arn
}
