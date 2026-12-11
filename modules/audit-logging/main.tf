# The Activity Log is Azure's control-plane audit trail. The portal keeps it for
# 90 days; routing it to Log Analytics makes it searchable with KQL. A hard daily
# cap keeps ingestion far inside the free 5 GB/month.
resource "azurerm_log_analytics_workspace" "audit" {
  name                = "${var.prefix}-audit-law"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "PerGB2018"
  retention_in_days   = var.retention_days
  daily_quota_gb      = var.daily_cap_gb

  tags = var.tags
}

resource "azurerm_monitor_diagnostic_setting" "activity_log" {
  name                       = "${var.prefix}-activity-log"
  target_resource_id         = var.subscription_id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.audit.id

  dynamic "enabled_log" {
    for_each = toset(["Administrative", "Security", "Policy", "Alert", "Recommendation", "ServiceHealth", "ResourceHealth", "Autoscale"])
    content {
      category = enabled_log.value
    }
  }
}

# Stops the audit workspace from being deleted by accident (or by an attacker
# without Owner rights). Terraform removes the lock first on destroy.
resource "azurerm_management_lock" "audit" {
  name       = "${var.prefix}-audit-no-delete"
  scope      = azurerm_log_analytics_workspace.audit.id
  lock_level = "CanNotDelete"
  notes      = "Protects the security audit log workspace."
}
