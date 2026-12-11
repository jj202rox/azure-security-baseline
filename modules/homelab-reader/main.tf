# Pull-based delivery to a home lab with no inbound exposure: a home-lab poller
# (n8n) reads fired alerts from the Alerts Management API. Its identity can
# read monitoring data only. The client secret is created outside Terraform
# (so it never lands in state) and goes straight into n8n.
data "azuread_client_config" "current" {}

resource "azuread_application" "poller" {
  display_name     = "${var.prefix}-homelab-alert-poller"
  owners           = [data.azuread_client_config.current.object_id]
  sign_in_audience = "AzureADMyOrg"
}

resource "azuread_service_principal" "poller" {
  client_id = azuread_application.poller.client_id
  owners    = [data.azuread_client_config.current.object_id]
}

resource "azurerm_role_assignment" "poller_monitoring_reader" {
  scope                = var.subscription_id
  role_definition_name = "Monitoring Reader"
  principal_id         = azuread_service_principal.poller.object_id
  principal_type       = "ServicePrincipal"
}
