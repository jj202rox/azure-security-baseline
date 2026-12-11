# Activity Log alerts are free to create and evaluate. Each rule watches one
# control-plane operation recommended for alerting by CIS Azure Foundations.
locals {
  rules = {
    "role-assignment-created"   = { op = "Microsoft.Authorization/roleAssignments/write", description = "Someone was granted an Azure role" }
    "policy-assignment-deleted" = { op = "Microsoft.Authorization/policyAssignments/delete", description = "An Azure Policy guardrail was removed" }
    "resource-lock-deleted"     = { op = "Microsoft.Authorization/locks/delete", description = "A resource lock was removed" }
    "diagnostic-setting-delete" = { op = "Microsoft.Insights/diagnosticSettings/delete", description = "A log export (diagnostic setting) was deleted" }
    "nsg-rule-changed"          = { op = "Microsoft.Network/networkSecurityGroups/securityRules/write", description = "A network security group rule was created or changed" }
    "nsg-deleted"               = { op = "Microsoft.Network/networkSecurityGroups/delete", description = "A network security group was deleted" }
    "public-ip-created"         = { op = "Microsoft.Network/publicIPAddresses/write", description = "A public IP address was created or changed" }
    "defender-plan-changed"     = { op = "Microsoft.Security/pricings/write", description = "A Defender for Cloud plan was changed" }
  }
}

resource "azurerm_monitor_action_group" "security" {
  name                = "${var.prefix}-security-alerts"
  resource_group_name = var.resource_group_name
  short_name          = "secalerts"

  email_receiver {
    name                    = "owner-email"
    email_address           = var.alert_email
    use_common_alert_schema = true
  }

  dynamic "webhook_receiver" {
    for_each = var.webhook_url == null ? [] : [1]
    content {
      name                    = "homelab-webhook"
      service_uri             = var.webhook_url
      use_common_alert_schema = true
    }
  }

  tags = var.tags
}

resource "azurerm_monitor_activity_log_alert" "rule" {
  for_each = local.rules

  name                = "${var.prefix}-${each.key}"
  resource_group_name = var.resource_group_name
  location            = "global"
  scopes              = [var.subscription_id]
  description         = each.value.description

  criteria {
    category       = "Administrative"
    operation_name = each.value.op
    status         = "Succeeded"
  }

  action {
    action_group_id = azurerm_monitor_action_group.security.id
  }

  tags = var.tags
}
