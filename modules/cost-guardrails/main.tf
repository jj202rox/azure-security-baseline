# The free trial's spending limit is the hard stop. This budget is the early
# warning: it flags real usage long before the credit runs out.
resource "azurerm_consumption_budget_subscription" "monthly" {
  name            = "${var.prefix}-monthly-cost"
  subscription_id = var.subscription_id
  amount          = var.amount
  time_grain      = "Monthly"

  time_period {
    start_date = var.start_date
  }

  notification {
    enabled        = true
    operator       = "GreaterThan"
    threshold      = 20
    threshold_type = "Actual"
    contact_emails = [var.alert_email]
    contact_groups = [var.action_group_id]
  }

  notification {
    enabled        = true
    operator       = "GreaterThan"
    threshold      = 80
    threshold_type = "Actual"
    contact_emails = [var.alert_email]
    contact_groups = [var.action_group_id]
  }

  notification {
    enabled        = true
    operator       = "GreaterThan"
    threshold      = 100
    threshold_type = "Forecasted"
    contact_emails = [var.alert_email]
    contact_groups = [var.action_group_id]
  }

  lifecycle {
    # Azure rewrites the start date; don't fight it.
    ignore_changes = [time_period]
  }
}
