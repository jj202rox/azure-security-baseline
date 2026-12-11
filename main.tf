data "azurerm_subscription" "current" {}

resource "azurerm_resource_group" "baseline" {
  name     = "${var.prefix}-rg"
  location = var.location

  tags = local.tags
}

locals {
  tags = {
    project    = "security-baseline"
    managed-by = "terraform"
    repository = "azure-security-baseline"
  }
}

module "audit_logging" {
  source = "./modules/audit-logging"

  prefix              = var.prefix
  subscription_id     = data.azurerm_subscription.current.id
  resource_group_name = azurerm_resource_group.baseline.name
  location            = var.location
  retention_days      = var.log_retention_days
  daily_cap_gb        = var.log_daily_cap_gb
  tags                = local.tags
}

module "policy_guardrails" {
  source = "./modules/policy-guardrails"

  prefix          = var.prefix
  subscription_id = data.azurerm_subscription.current.id
  location        = var.location
  alert_email     = var.alert_email
}

module "security_alerts" {
  source = "./modules/security-alerts"

  prefix              = var.prefix
  subscription_id     = data.azurerm_subscription.current.id
  resource_group_name = azurerm_resource_group.baseline.name
  alert_email         = var.alert_email
  webhook_url         = var.alert_webhook_url
  tags                = local.tags
}

module "cost_guardrails" {
  source = "./modules/cost-guardrails"
  count  = var.enable_budget ? 1 : 0

  prefix          = var.prefix
  subscription_id = data.azurerm_subscription.current.id
  amount          = var.monthly_budget_usd
  start_date      = var.budget_start_date
  alert_email     = var.alert_email
  action_group_id = module.security_alerts.action_group_id
}

module "homelab_reader" {
  source = "./modules/homelab-reader"
  count  = var.enable_homelab_reader ? 1 : 0

  prefix          = var.prefix
  subscription_id = data.azurerm_subscription.current.id
}
