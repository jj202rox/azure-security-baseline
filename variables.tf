variable "subscription_id" {
  description = "Azure subscription to harden."
  type        = string
}

variable "location" {
  description = "Region for regional resources. The allowed-locations policy permits only this Region."
  type        = string
  default     = "eastus2"
}

variable "prefix" {
  description = "Name prefix for every resource."
  type        = string
  default     = "secbase"

  validation {
    condition     = can(regex("^[a-z][a-z0-9]{1,11}$", var.prefix))
    error_message = "Lowercase letters and digits, 2-12 characters, starting with a letter (storage account name rules)."
  }
}

variable "alert_email" {
  description = "Email address for security and budget alerts."
  type        = string

  validation {
    condition     = can(regex("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$", var.alert_email))
    error_message = "Must be an email address."
  }
}

variable "alert_webhook_url" {
  description = "Optional HTTPS webhook (for example a home-lab n8n workflow) that also receives alerts."
  type        = string
  default     = null
  sensitive   = true

  validation {
    condition     = var.alert_webhook_url == null || can(regex("^https://", var.alert_webhook_url))
    error_message = "The webhook must use HTTPS."
  }
}

variable "log_retention_days" {
  description = "Log Analytics retention. 30 days is included at no charge."
  type        = number
  default     = 30
}

variable "log_daily_cap_gb" {
  description = "Hard daily ingestion cap for the workspace, so logging can never exceed the free 5 GB/month."
  type        = number
  default     = 0.1
}

variable "monthly_budget_usd" {
  description = "Monthly budget that triggers alerts."
  type        = number
  default     = 5
}

variable "budget_start_date" {
  description = "First day of the month the budget starts (RFC 3339, must be the 1st)."
  type        = string
  default     = "2026-12-01T00:00:00Z"
}

variable "enable_budget" {
  description = "Create the Cost Management budget."
  type        = bool
  default     = true
}

variable "enable_homelab_reader" {
  description = "Create a read-only identity a home-lab poller (n8n) uses to pull fired alerts, with no inbound exposure."
  type        = bool
  default     = false
}
