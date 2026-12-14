# Tenant Root (`tenant-root`)

Standalone Terraform workspace that deploys the Azure Landing Zones (ALZ) management group hierarchy, Azure Policy definitions/initiatives/assignments, and custom RBAC definitions under the Tenant Root Group using `Azure/avm-ptn-alz/azurerm`.

- **Holds**: Management groups (`platform`, `landing-zones`, `sandbox`, `decommissioned`), policy assignments, and policy managed identities (no application workloads).
- **ACME Corp Example**: Top-level governance root (`alz`) enforcing enterprise guardrails across all ACME Corp subscriptions.
