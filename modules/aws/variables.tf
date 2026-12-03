variable "name" {
  description = "Budget name, also used for the SNS topic."
  type        = string
}

variable "monthly_limit" {
  description = "Monthly spend limit in `currency`."
  type        = number
}

variable "currency" {
  description = "Budget currency (AWS budgets are in USD unless the account is billed otherwise)."
  type        = string
  default     = "USD"
}

variable "emails" {
  description = "Email addresses that receive alerts (each must confirm the SNS subscription)."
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

variable "cost_filters" {
  description = "Optional AWS Budgets cost filters, e.g. { TagKeyValue = [\"user:team$platform\"] } or { LinkedAccount = [\"123456789012\"] }."
  type        = map(list(string))
  default     = {}
}

variable "tags" {
  description = "Tags added to the budget and the SNS topic."
  type        = map(string)
  default     = {}
}

variable "sns_kms_key_id" {
  description = "KMS key (ID, ARN or alias) that encrypts the SNS topic. Use a customer managed key whose policy lets budgets.amazonaws.com use it; the AWS managed alias/aws/sns key does not allow that, and notifications would silently stop. null leaves the topic unencrypted."
  type        = string
  default     = null
}
