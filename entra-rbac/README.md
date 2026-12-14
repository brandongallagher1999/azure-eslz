# Entra ID & Tenant RBAC (`entra-rbac`)

Standalone Terraform workspace (separate from `management-groups/`) for tenant-wide Microsoft Entra ID governance and Azure RBAC role assignments.

- **Holds**: Entra ID security groups, service principals/OIDC apps, Entra ID directory role assignments, and cross-scope Azure RBAC assignments (targeting management groups or subscriptions) via `hashicorp/azuread` and `Azure/avm-res-authorization-roleassignment/azurerm`.
- **Why Separate**: Entra ID objects and tenant-level RBAC operate at the Entra tenant plane rather than inside a specific management group's Azure Resource Manager hierarchy.
- **ACME Corp Example**: Security groups `grp-acme-platform-admins-prod`, `grp-acme-network-admins-prod`, `grp-acme-security-readers-prod`, and `grp-acme-corp-contributors-prod` bound to ACME Corp's management groups (`platform`, `connectivity`, `corp`).
