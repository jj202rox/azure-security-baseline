output "assignment_names" {
  description = "Policy assignment names."
  value       = concat(sort([for a in azurerm_subscription_policy_assignment.deny : a.name]), [azurerm_subscription_policy_assignment.mcsb.name])
}
