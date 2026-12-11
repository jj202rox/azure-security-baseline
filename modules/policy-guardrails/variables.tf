variable "prefix" {
  description = "Name prefix."
  type        = string
}

variable "subscription_id" {
  description = "Subscription resource ID (/subscriptions/...)."
  type        = string
}

variable "location" {
  description = "The only Region resources may be created in."
  type        = string
}

variable "alert_email" {
  description = "Defender for Cloud security contact."
  type        = string
}
