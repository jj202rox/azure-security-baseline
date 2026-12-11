output "action_group_id" {
  description = "Action group ID."
  value       = azurerm_monitor_action_group.security.id
}

output "rule_names" {
  description = "Alert rule names."
  value       = sort([for r in azurerm_monitor_activity_log_alert.rule : r.name])
}
