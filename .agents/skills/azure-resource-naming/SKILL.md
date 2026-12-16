---
name: azure-resource-naming
description: >-
  Use this skill whenever creating, modifying, or reviewing Azure resources,
  Terraform modules, or landing zone workspaces in this repository to ensure
  every resource and module follows Microsoft Cloud Adoption Framework (CAF)
  resource naming conventions via Azure/avm-utl-naming/azure.
---

# Azure Resource Naming Convention Skill

All Azure resources, modules, and subscriptions in this repository must follow Microsoft's [Cloud Adoption Framework (CAF) resource naming best practices](https://learn.microsoft.com/en-us/azure/cloud-adoption-framework/ready/azure-best-practices/resource-naming).

## Standard Naming Pattern

Use lowercase, hyphen-delimited segments (omitting hyphens only where Azure resource rules forbid them, such as Storage Accounts):

```text
<abbrev>-<workload>-<environment>-<region>-<instance>
```

| Segment | Description | Allowed Examples |
| --- | --- | --- |
| `<abbrev>` | Official CAF resource type abbreviation | `rg`, `vnet`, `snet`, `log`, `aa`, `nsg`, `kv`, `st`, `id` ([see abbreviations](./references/abbreviations.md)) |
| `<workload>` | Application, platform domain, or purpose | `alz-mgmt`, `alz-conn`, `identity`, `corp-app`, `online-web`, `sbx-team` |
| `<environment>` | Short lifecycle environment code | `prod`, `nonprod`, `stg`, `qa`, `dev`, `sbx`, `plt` |
| `<region>` | Short Azure region code | `cae` (`canadaeast`), `cac` (`canadacentral`), `eus2` (`eastus2`), `wus2` (`westus2`) |
| `<instance>` | Zero-padded 3-digit instance counter | `001`, `002` |

## Required Terraform Implementation (`Azure/avm-utl-naming/azure`)

Every Terraform workspace creating Azure resources must instantiate the AVM naming utility module (`Azure/avm-utl-naming/azure`) rather than hardcoding resource prefixes or hand-building resource names:

```hcl
module "naming" {
  source  = "Azure/avm-utl-naming/azure"
  version = "~> 0.3"

  suffix = [local.workload, local.environment, local.region_short, local.instance]
}
```

### Usage Rules

1. **Standard Resources**: Use `module.naming.names.<resource_type>.name` (e.g., `module.naming.names.resource_group.name`, `module.naming.names.virtual_network.name`, `module.naming.names.automation_account.name`).
2. **Globally Unique Resources**: Use `.name_unique` for globally scoped resources (`storage_account`, `key_vault`, `log_analytics_workspace` when global uniqueness is required, etc.).
3. **Multiple Instances of the Same Type**: Use `for_each` on a dedicated `Azure/avm-utl-naming/azure` block (e.g., `for_each = toset(["network", "workload"])` for resource groups, or `for_each = toset(["app", "data"])` for subnets).
4. **Resources Without a Direct `avm-utl-naming` Entry**:
   - **Subscriptions**: `sub-<workload>-<environment>-<instance>` (e.g., `sub-corp-app-prod-001`).
   - **VNet Peerings**: `peer-<local-vnet>-to-<remote>` (e.g., `peer-corp-app-prod-cae-001-to-hub`).
   - **Management Groups**: Follow the ALZ hierarchy IDs (`platform`, `management`, `connectivity`, `identity`, `landing-zones`, `corp`, `online`, `sandbox`, `decommissioned`).

## Verification Checklist

Before finishing any Terraform change:

1. Confirm every resource and AVM module `name` (or `*_name`) input pulls from `module.naming*` (or follows the `sub-`/`peer-` CAF pattern where `avm-utl-naming` does not cover the scope).
2. Confirm every `module` block has the `# Resources:` + `# Purpose:` comment above it, and every `resource`, `data`, `provider`, and `locals` block has a brief `#` comment above it (see `terraform-eslz-conventions`).
3. Confirm no legacy or non-CAF prefixes remain (e.g., use `log-` for Log Analytics workspaces, not `law-`; use `id-` for managed identities, not `umi-`).
4. Confirm lengths and character restrictions are respected (for example, Storage Accounts <= 24 lowercase alphanumeric characters with no hyphens; Automation Accounts <= 50 chars; Resource Groups <= 90 chars).
5. Run `terraform fmt -check -recursive`, `terraform init -backend=false`, and `terraform validate` when Terraform is available.
