variable "prefix" {
  description = "Name prefix."
  type        = string
}

variable "subscription_id" {
  description = "Subscription resource ID (/subscriptions/...)."
  type        = string
}

variable "amount" {
  description = "Monthly budget in the billing currency."
  type        = number
}

variable "start_date" {
  description = "Budget start (first day of a month, RFC 3339)."
  type        = string
}

variable "alert_email" {
  description = "Budget alert email."
  type        = string
}

variable "action_group_id" {
  description = "Action group that also receives budget alerts."
  type        = string
}
