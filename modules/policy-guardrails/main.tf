locals {
  builtin = "/providers/Microsoft.Authorization/policyDefinitions"

  # Preventive guardrails (Deny) on top of the audit-only benchmark below.
  deny_policies = {
    "allowed-locations" = {
      definition = "e56962a6-4747-49cd-b67b-bf8b01975c4c"
      display    = "Allowed locations"
      parameters = { listOfAllowedLocations = { value = [var.location] } }
    }
    "allowed-rg-locations" = {
      definition = "e765b5de-1225-4ba3-bd56-1ac6695af988"
      display    = "Allowed locations for resource groups"
      parameters = { listOfAllowedLocations = { value = [var.location] } }
    }
    "storage-no-public-access" = {
      definition = "4fa4b6c0-31ca-4c0d-b10d-24b96f62a751"
      display    = "Storage account public access should be disallowed"
      parameters = { effect = { value = "Deny" } }
    }
    "storage-https-only" = {
      definition = "404c3081-a854-4457-ae30-26a93ef643f9"
      display    = "Secure transfer to storage accounts should be enabled"
      parameters = { effect = { value = "Deny" } }
    }
    "storage-min-tls12" = {
      definition = "fe83a0eb-a853-422d-aac2-1bffd182c5d0"
      display    = "Storage accounts should have the specified minimum TLS version"
      parameters = { effect = { value = "Deny" }, minimumTlsVersion = { value = "TLS1_2" } }
    }
  }
}

resource "azurerm_subscription_policy_assignment" "deny" {
  for_each = local.deny_policies

  name                 = "${var.prefix}-${each.key}"
  display_name         = "[${var.prefix}] ${each.value.display}"
  subscription_id      = var.subscription_id
  policy_definition_id = "${local.builtin}/${each.value.definition}"
  parameters           = jsonencode(each.value.parameters)
}

# Microsoft cloud security benchmark: ~200 checks that feed the Defender for
# Cloud secure score. Free. Azure requires an identity because a few policies
# are DeployIfNotExists; the identity gets no role assignments, so it can
# evaluate compliance but never remediate (change) anything.
resource "azurerm_subscription_policy_assignment" "mcsb" {
  name                 = "${var.prefix}-mcsb"
  display_name         = "[${var.prefix}] Microsoft cloud security benchmark"
  subscription_id      = var.subscription_id
  policy_definition_id = "/providers/Microsoft.Authorization/policySetDefinitions/1f3afdf9-d0c9-4c3d-847f-89da613e70a8"
  location             = var.location

  identity {
    type = "SystemAssigned"
  }
}

# Defender for Cloud: pin every plan this lab could touch to the Free tier, so
# no paid plan can be switched on without showing up as Terraform drift.
resource "azurerm_security_center_subscription_pricing" "free" {
  #checkov:skip=CKV_AZURE_19:Paid Defender plans cost money per resource; this baseline deliberately pins every plan to Free (cost rule).
  #checkov:skip=CKV_AZURE_234:Paid Defender plans cost money per resource; this baseline deliberately pins every plan to Free (cost rule).
  #checkov:skip=CKV_AZURE_271:Paid Defender plans cost money per resource; this baseline deliberately pins every plan to Free (cost rule).
  #checkov:skip=CKV_AZURE_273:Paid Defender plans cost money per resource; this baseline deliberately pins every plan to Free (cost rule).
  #checkov:skip=CKV_AZURE_275:Paid Defender plans cost money per resource; this baseline deliberately pins every plan to Free (cost rule).
  #checkov:skip=CKV_AZURE_276:Paid Defender plans cost money per resource; this baseline deliberately pins every plan to Free (cost rule).
  #checkov:skip=CKV_AZURE_277:Paid Defender plans cost money per resource; this baseline deliberately pins every plan to Free (cost rule).
  #checkov:skip=CKV_AZURE_278:Paid Defender plans cost money per resource; this baseline deliberately pins every plan to Free (cost rule).
  #checkov:skip=CKV_AZURE_55:Paid Defender plans cost money per resource; this baseline deliberately pins every plan to Free (cost rule).
  #checkov:skip=CKV_AZURE_61:Paid Defender plans cost money per resource; this baseline deliberately pins every plan to Free (cost rule).
  #checkov:skip=CKV_AZURE_69:Paid Defender plans cost money per resource; this baseline deliberately pins every plan to Free (cost rule).
  #checkov:skip=CKV_AZURE_84:Paid Defender plans cost money per resource; this baseline deliberately pins every plan to Free (cost rule).
  #checkov:skip=CKV_AZURE_87:Paid Defender plans cost money per resource; this baseline deliberately pins every plan to Free (cost rule).
  for_each = toset(["CloudPosture", "VirtualMachines", "StorageAccounts", "KeyVaults", "Arm", "AppServices", "SqlServers", "Containers"])

  tier          = "Free"
  resource_type = each.value
}

resource "azurerm_security_center_contact" "security" {
  #checkov:skip=CKV_AZURE_20:A phone number would publish personal data in a public repo; email alerts are configured.
  name                = "default"
  email               = var.alert_email
  alert_notifications = true
  alerts_to_admins    = true
}
