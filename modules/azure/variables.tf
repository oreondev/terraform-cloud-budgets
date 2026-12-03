variable "name" {
  description = "Budget name, also used for the action group."
  type        = string
}

variable "subscription_id" {
  description = "Subscription GUID the budget applies to."
  type        = string
}

variable "monthly_limit" {
  description = "Monthly limit in the subscription's billing currency."
  type        = number
}

variable "emails" {
  description = "Email addresses that receive alerts."
  type        = list(string)
}

variable "actual_thresholds" {
  description = "Percentages of the limit at which to alert on actual spend."
  type        = list(number)
  default     = [50, 80, 100]
}

variable "forecast_thresholds" {
  description = "Percentages of the limit at which to alert on forecasted month-end spend."
  type        = list(number)
  default     = [100]
}

variable "start_date" {
  description = "First day of a month, RFC3339, e.g. 2026-11-01T00:00:00Z. Azure requires the budget to start on the 1st."
  type        = string
}

variable "end_date" {
  description = "Optional end date (RFC3339). Defaults to ten years after start when null."
  type        = string
  default     = null
}

variable "create_action_group" {
  description = "Also create an Azure Monitor action group (for webhooks, SMS, Logic Apps). Needs action_group_resource_group_name."
  type        = bool
  default     = false
}

variable "action_group_resource_group_name" {
  description = "Resource group for the action group. Required when create_action_group is true."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags added to the action group."
  type        = map(string)
  default     = {}
}
