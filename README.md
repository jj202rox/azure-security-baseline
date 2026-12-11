# azure-security-baseline

Terraform security baseline for a single Azure subscription, deployed on a free trial for **under $0.01/month**.

> **Status: deployed and alert-tested.** A test network security group (create → open a rule → delete) fired the `nsg-rule-changed` and `nsg-deleted` alerts about 5 minutes later. The first apply also fired `defender-plan-changed` and `role-assignment-created` for Terraform's own changes, which is exactly what those rules should catch. Part of a set: [aws-security-baseline](https://github.com/jj202rox/aws-security-baseline) (deployed) and [gcp-security-baseline](https://github.com/jj202rox/gcp-security-baseline) (validated).

## What it builds

| Module | Resources | Why |
|---|---|---|
| `audit-logging` | Log Analytics workspace, subscription Activity Log diagnostic setting, `CanNotDelete` lock | Makes the control-plane audit trail searchable with KQL. A **0.1 GB/day hard cap** means ingestion can never pass the free 5 GB/month. The lock protects the evidence. |
| `policy-guardrails` | 5 Deny policy assignments, Microsoft cloud security benchmark, 8 Defender plans pinned to Free, security contact | Prevents: resources outside the chosen Region, public storage, non-HTTPS storage, storage below TLS 1.2. The benchmark (about 200 checks) feeds the Defender for Cloud secure score at no cost. |
| `security-alerts` | Action group (email plus optional webhook), 8 Activity Log alerts | Role assignments, policy assignment deletes, lock deletes, diagnostic setting deletes, NSG rule changes, NSG deletes, public IPs, Defender plan changes (CIS Azure Foundations section 5.2). |
| `cost-guardrails` | Monthly budget | $5 budget with alerts at 20% and 80% actual and 100% forecast. |
| `bootstrap/` | State storage account, container, role assignment | Shared-key access is off; Terraform reaches state with Entra ID (RBAC) only. Versioned, with 7-day soft delete. |

## Design decisions

- **Only free alert types.** Activity Log alerts are free to create and evaluate. Action groups include 1,000 emails and 100,000 webhooks a month. Metric and log-search alerts, which are billed, aren't used.
- **Alerts can go to a home lab.** Set `alert_webhook_url` and the action group also posts the common alert schema to that HTTPS endpoint. I use an n8n workflow that already triages AWS and home-lab alerts.
- **The benchmark can't change anything.** Azure requires a managed identity on any assignment that contains DeployIfNotExists policies. This identity has **no role assignments**, so it can evaluate compliance but never remediate.
- **Defender plans are pinned to Free.** Paid Defender plans bill per resource. Managing them in code means turning one on shows up as Terraform drift, and the `defender-plan-changed` alert fires.
- **Two cost layers, not a kill switch.** The free trial's spending limit is a hard cap, unlike GCP (see the kill-switch function in the GCP repo). The budget is the early warning.
- **One Region.** An allowed-locations policy permits only `eastus2`, which shrinks the attack surface and blocks accidental spend elsewhere. Global resources such as action groups and alert rules are exempt by design.

### Documented exceptions (Checkov)

| Check(s) | Reason |
|---|---|
| CKV_AZURE_19, 55, 61, 69, 84, 87, 234, 271, 273, 275–278 | They ask for paid Defender plans. This baseline deliberately keeps every plan on Free. |
| CKV_AZURE_20 | A security contact phone number would put personal data in a public repo. Email is configured. |
| Bootstrap storage: CKV_AZURE_33, 59, 206; CKV2_AZURE_1, 21, 33, 40, 41 | Lab-scale trade-offs. No private endpoint (costs money), LRS, Microsoft-managed keys. Shared keys and SAS are disabled. |

## Home-lab alert delivery (optional, pull-only)

Set `enable_homelab_reader = true` to create an Entra ID app (`modules/homelab-reader`) with **Monitoring Reader** on the subscription and nothing else. An n8n workflow in my home lab polls the Alerts Management API once a minute, fetches the detail of each new fired alert (caller, operation, source IP) and sends it to a local-LLM triage workflow with human approval in Discord.

- **Nothing in the home lab is exposed to the internet.** The home lab calls out; Azure never calls in.
- **The client secret is created outside Terraform**, so it never lands in state. It goes straight into n8n's encrypted credential store and expires with the trial.
- **Free.** Entra app registrations, role assignments and Alerts Management reads cost nothing.
- **Tested.** A test NSG rule allowing RDP from anywhere reached the home-lab triage about 9 minutes later: Azure's alert delay plus one poll. The poller's own role assignment was flagged too.

## What I learned deploying it

- **azurerm v5 doesn't register resource providers automatically.** A new subscription has almost none registered, so the first apply failed with `MissingSubscriptionRegistration`. Register them once, for free (see Usage).
- **The benchmark initiative needs a managed identity** even when you never remediate. I gave it a role-less identity, which is the least privilege that satisfies the API.
- **Activity Log alerts take about 5 minutes.** Plan alert testing around that delay.

## Estimated cost

| Item | Free allowance | Expected use | Cost |
|---|---|---|---|
| Log Analytics ingestion | 5 GB/month | a few MB (capped at 0.1 GB/day) | $0 |
| Log Analytics retention | 31 days included | 30 days | $0 |
| Activity Log alerts | free | 8 rules | $0 |
| Action group notifications | 1,000 emails, 100,000 webhooks/month | dozens | $0 |
| Policy, Defender Free tier, budget, locks | free | | $0 |
| State storage (Standard LRS) | | a few KB | under $0.01 |

## CI pipeline

GitHub Actions (`.github/workflows/terraform-ci.yml`) runs with a read-only token and no cloud credentials:

1. `terraform fmt -check` and `terraform validate` for the root and `bootstrap/`
2. tflint with the azurerm ruleset
3. Checkov security scan: 0 failed, every exception documented inline

## Usage

```bash
az login
for ns in Microsoft.Storage Microsoft.OperationalInsights Microsoft.Insights Microsoft.Security \
          Microsoft.PolicyInsights Microsoft.Consumption Microsoft.AlertsManagement Microsoft.Network; do
  az provider register --namespace "$ns"
done
cd bootstrap && terraform init && terraform apply -var subscription_id=YOUR_SUBSCRIPTION && cd ..
cp backend.hcl.example backend.hcl            # values from the bootstrap output
cp terraform.tfvars.example terraform.tfvars  # subscription_id, alert_email
terraform init -backend-config=backend.hcl
terraform plan
```

Teardown: `terraform destroy`, then `terraform destroy` in `bootstrap/`. Terraform removes the resource lock before the workspace.
