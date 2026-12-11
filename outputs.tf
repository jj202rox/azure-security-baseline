output "log_analytics_workspace" {
  description = "Workspace holding the subscription Activity Log."
  value       = module.audit_logging.workspace_name
}

output "policy_assignments" {
  description = "Azure Policy assignments at subscription scope."
  value       = module.policy_guardrails.assignment_names
}

output "alert_rules" {
  description = "Activity Log alert rules."
  value       = module.security_alerts.rule_names
}
