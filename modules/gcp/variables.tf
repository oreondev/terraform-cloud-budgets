variable "name" {
  description = "Budget display name."
  type        = string
}

variable "billing_account" {
  description = "Billing account ID, e.g. 012345-6789AB-CDEF01."
  type        = string
}

variable "project_numbers" {
  description = "Project NUMBERS (not IDs) the budget covers. Empty = the whole billing account."
  type        = list(string)
  default     = []
}

variable "monitoring_project" {
  description = "Project ID that holds the notification channels (usually your monitoring or ops project)."
  type        = string
}

variable "monthly_limit" {
  description = "Monthly spend limit in currency_code."
  type        = number
}

variable "currency_code" {
  description = "Must match the billing account currency."
  type        = string
  default     = "USD"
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

variable "credit_types_treatment" {
  description = "INCLUDE_ALL_CREDITS, EXCLUDE_ALL_CREDITS or INCLUDE_SPECIFIED_CREDITS."
  type        = string
  default     = "INCLUDE_ALL_CREDITS"
}

variable "pubsub_topic" {
  description = "Optional Pub/Sub topic (projects/x/topics/y) for programmatic notifications."
  type        = string
  default     = null
}

variable "disable_default_iam_recipients" {
  description = "Stop emailing every Billing Account Administrator/User; rely on the channels above."
  type        = bool
  default     = true
}
