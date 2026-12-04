output "budget_id" {
  value = azurerm_consumption_budget_subscription.this.id
}

output "action_group_id" {
  value = var.create_action_group ? azurerm_monitor_action_group.this[0].id : null
}
