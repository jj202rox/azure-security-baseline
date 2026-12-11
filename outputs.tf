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

output "homelab_poller_client_id" {
  description = "Client ID of the home-lab alert poller (null when disabled)."
  value       = try(module.homelab_reader[0].client_id, null)
}

output "homelab_poller_app_object_id" {
  description = "Application object ID, for creating the poller's client secret (null when disabled)."
  value       = try(module.homelab_reader[0].application_object_id, null)
}
