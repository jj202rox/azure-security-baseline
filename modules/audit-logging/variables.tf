variable "prefix" {
  description = "Name prefix."
  type        = string
}

variable "subscription_id" {
  description = "Subscription resource ID (/subscriptions/...)."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group for the workspace."
  type        = string
}

variable "location" {
  description = "Workspace Region."
  type        = string
}

variable "retention_days" {
  description = "Workspace retention in days."
  type        = number
}

variable "daily_cap_gb" {
  description = "Daily ingestion cap in GB."
  type        = number
}

variable "tags" {
  description = "Tags."
  type        = map(string)
}
