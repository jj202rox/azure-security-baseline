output "client_id" {
  description = "Application (client) ID for the poller."
  value       = azuread_application.poller.client_id
}

output "application_object_id" {
  description = "Application object ID (for creating the client secret)."
  value       = azuread_application.poller.object_id
}
