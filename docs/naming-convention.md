# Azure Resource Naming Convention

This repository enforces Microsoft's [Cloud Adoption Framework (CAF) resource naming and tagging guidance](https://learn.microsoft.com/en-us/azure/cloud-adoption-framework/ready/azure-best-practices/resource-naming) across every Terraform workspace, module, and resource.

## Standard Naming Structure

All resources follow a consistent, lowercase, hyphen-delimited structure (with hyphens omitted automatically by `Azure/avm-utl-naming/azure` for services that disallow them, such as Storage Accounts):

```text
<abbrev>-<workload>-<environment>-<region>-<instance>
```

| Segment | Purpose | Examples |
| --- | --- | --- |
| `<abbrev>` | Official Microsoft CAF abbreviation | `rg`, `vnet`, `snet`, `log`, `aa`, `nsg`, `kv`, `st`, `id` |
| `<workload>` | Platform capability or application code | `alz-mgmt`, `alz-conn`, `identity`, `corp-app`, `online-web`, `sbx-team` |
| `<environment>` | Lifecycle stage | `prod`, `nonprod`, `stg`, `qa`, `dev`, `sbx`, `plt` |
| `<region>` | Short Azure region identifier | `cae` (`canadaeast`), `cac` (`canadacentral`), `eus2` (`eastus2`), `weu` (`westeurope`) |
| `<instance>` | 3-digit instance counter | `001`, `002` |

## Automated Enforcement with `Azure/avm-utl-naming/azure`

Every workspace creating Azure resources instantiates the official AVM utility module [`Azure/avm-utl-naming/azure`](https://registry.terraform.io/modules/Azure/avm-utl-naming/azure):

```hcl
module "naming" {
  source  = "Azure/avm-utl-naming/azure"
  version = "~> 0.3"

  suffix = [local.workload, local.environment, local.region_short, local.instance]
}
```

### Multi-Instance Resources (Resource Groups & Subnets)

When a subscription or VNet contains multiple resources of the same type (such as `network` and `workload` resource groups, or `app` and `data` subnets), instantiate `Azure/avm-utl-naming/azure` with `for_each`:

```hcl
module "naming_rg" {
  for_each = toset(["network", "workload"])

  source  = "Azure/avm-utl-naming/azure"
  version = "~> 0.3"

  suffix = [local.workload, each.key, local.environment, local.region_short, local.instance]
}
```

### Global Uniqueness

For resources with globally unique names (such as Storage Accounts and Key Vaults) or shared workspaces where collisions are possible, use `.name_unique` instead of `.name`.

## Scope-Specific Conventions

| Resource / Scope | Convention | Example |
| --- | --- | --- |
| **Resource Group** | `module.naming.names.resource_group.name` | `rg-alz-mgmt-prod-cae-001` |
| **Log Analytics Workspace** | `module.naming.names.log_analytics_workspace.name` | `log-alz-mgmt-prod-cae-001` *(CAF uses `log`, not `law`)* |
| **Automation Account** | `module.naming.names.automation_account.name` | `aa-alz-mgmt-prod-cae-001` |
| **Virtual Network** | `module.naming.names.virtual_network.name` | `vnet-corp-app-prod-cae-001` |
| **Subnet** | `module.naming_subnets["<role>"].names.subnet.name` | `snet-app-prod-cae-001` |
| **VNet Peering** | `peer-<local-vnet>-to-<remote>` | `peer-vnet-corp-app-prod-cae-001-to-hub` |
| **Subscription** | `sub-<workload>-<environment>-<instance>` | `sub-corp-app-prod-001` |
| **Entra ID Security Group** | `grp-<org>-<persona>-<environment>` | `grp-acme-platform-admins-prod` |
| **Management Group** | ALZ standard hierarchy IDs | `platform`, `management`, `connectivity`, `identity`, `landing-zones`, `corp`, `online`, `sandbox`, `decommissioned` |

## ACME Corp End-to-End Naming Example

For an organization **ACME Corp** (`acme`) deploying in `canadaeast` (`cae`) with `instance = "001"`:

- **Entra ID & Tenant RBAC (`entra-rbac/`)**: `grp-acme-platform-admins-prod`, `grp-acme-network-admins-prod`, `grp-acme-security-readers-prod`, `grp-acme-corp-contributors-prod`
- **Platform Management (`management`)**: `sub-acme-mgmt-prod-001`, `rg-acme-mgmt-prod-cae-001`, `log-acme-mgmt-prod-cae-001`, `aa-acme-mgmt-prod-cae-001`
- **Platform Connectivity (`connectivity`)**: `sub-acme-conn-prod-001`, `rg-acme-conn-prod-cae-001`, `vnet-acme-conn-prod-cae-001`
- **Platform Identity (`identity`)**: `sub-acme-identity-prod-001`, `rg-acme-identity-network-prod-cae-001`, `vnet-acme-identity-prod-cae-001`, `snet-adds-prod-cae-001`, `peer-vnet-acme-identity-prod-cae-001-to-hub`
- **Corp Landing Zone (`corp` — ACME ERP)**: `sub-acme-erp-prod-001`, `rg-acme-erp-network-prod-cae-001`, `rg-acme-erp-workload-prod-cae-001`, `vnet-acme-erp-prod-cae-001`, `snet-app-prod-cae-001`, `stacmeerpprodcae001`
- **Online Landing Zone (`online` — ACME Storefront)**: `sub-acme-shop-prod-001`, `rg-acme-shop-network-prod-cae-001`, `vnet-acme-shop-prod-cae-001`, `snet-web-prod-cae-001`, `stacmeshopprodcae001`
- **Sandbox (`sandbox` — ACME ML R&D)**: `sub-acme-ml-sbx-001`, `rg-acme-ml-sbx-cae-001`, `vnet-acme-ml-sbx-cae-001`, `snet-default-sbx-cae-001`

See [management-groups.md](management-groups.md) for what Azure resources each management group holds, and [.agents/skills/azure-resource-naming/references/abbreviations.md](../.agents/skills/azure-resource-naming/references/abbreviations.md) for the full abbreviations reference table.
