variable "prefix" {
  description = "Name prefix."
  type        = string
}

variable "subscription_id" {
  description = "Subscription resource ID (/subscriptions/...)."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group for the alert resources."
  type        = string
}

variable "alert_email" {
  description = "Alert email address."
  type        = string
}

variable "webhook_url" {
  description = "Optional HTTPS webhook."
  type        = string
  default     = null
  sensitive   = true
}

variable "tags" {
  description = "Tags."
  type        = map(string)
}
