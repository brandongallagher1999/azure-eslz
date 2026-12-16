---
description: Repository rules for Azure ESLZ Terraform workspaces and Microsoft CAF resource naming.
---

# Repository Engineering Rules

## 1. Mandatory Azure CAF Naming Convention

Every Azure resource and Terraform module in this repository **must** adhere to Microsoft's [Cloud Adoption Framework (CAF) Resource Naming Convention](https://learn.microsoft.com/en-us/azure/cloud-adoption-framework/ready/azure-best-practices/resource-naming).

- **Use the AVM Naming Module**: Every Terraform workspace that creates Azure resources **must** instantiate `Azure/avm-utl-naming/azure` (`module "naming"`) and consume its generated outputs (`module.naming.names.<resource_type>.name` or `.name_unique`). Do not hardcode resource type prefixes or concatenate ad-hoc resource names when `avm-utl-naming` supports the resource type.
- **Standard Segment Order**: `suffix = [local.workload, local.environment, local.region_short, local.instance]` producing `<abbrev>-<workload>-<environment>-<region>-<instance>`.
- **Official CAF Abbreviations Only**: Use exact Microsoft CAF abbreviations (for example: `rg`, `vnet`, `snet`, `peer`, `log`—never `law`, `aa`, `nsg`, `kv`, `st`, `id`—never `umi`).
- **Scopes Not Covered by `avm-utl-naming`**:
  - Subscriptions: `sub-<workload>-<environment>-<instance>`
  - Virtual Network Peerings: `peer-<local-vnet>-to-<remote>`
- When creating or modifying Azure resources, activate the `azure-resource-naming` skill at `.agents/skills/azure-resource-naming/SKILL.md`.

## 2. Terraform Workspace & Module Conventions

- **No `.tfvars`, `main.tf`, or `outputs.tf` Files**: Keep all configuration in pure HCL `.tf` files. Never introduce `.tfvars`, `.tfvars.example`, `main.tf`, or `outputs.tf`.
- **Standard Workspace File Split (`locals.tf`, `shared.tf`, `sub-*.tf`)**: Place workspace-wide `locals` in `locals.tf` and any workspace-shared resources, `data` lookups, or shared outputs in `shared.tf` across all workspaces. Under leaf management group folders (`management-groups/...`), place each subscription, its resources, its aliased providers, and its subscription-scoped `output` blocks (`sub_<name>_*`) in a dedicated `sub-<workload>-<environment>-<instance>.tf` file (namespaced to avoid collisions).
- **Dual Commented Backends (`backend.tf`)**: Every workspace's `backend.tf` **must** contain commented equivalent configuration blocks for both an Azure Storage Account (`backend "azurerm"`) and a Terraform Cloud / HCP Terraform workspace (`cloud`).
- **Never Assume Pre-Existing Subscriptions**: Never ask for or hardcode a pre-existing `subscription_id` anywhere in the landing zone repository. Every subscription `.tf` file must create its own subscription via `Azure/avm-ptn-alz-sub-vending/azure` and wire `module.sub_<name>.subscription_id` (or `resource_group_resource_ids[...]`) into downstream modules and aliased providers.
- **Repeatable Values in `locals`**: Keep repeatable workspace settings—such as `location`, `region_short`, `workload`, `environment`, `instance`, `enable_telemetry`, `tags`, `billing_scope`, address spaces, and resource provider maps—in `locals` inside `locals.tf` or `sub-*.tf` and pass `tags = ...` to every resource and module that supports tagging.
- **Management-Group-Mirrored Layout**: Each leaf management group under `management-groups/` is a standalone Terraform workspace scoped to that management group.
- **Direct AVM Composition**: Compose official Azure Verified Modules directly in each subscription `.tf` file (for example, `Azure/avm-res-network-virtualnetwork/azurerm` referencing `module.sub_<name>.resource_group_resource_ids[...]`) rather than hiding modules behind custom wrapper abstractions.
- **Explanatory Block Comments**: Every `module` block **must** have a brief `# Resources: ...` / `# Purpose: ...` comment directly above it listing major Azure resources created and what it does; every `resource`, `data`, `provider`, `locals`, and `output` block **must** have a brief `#` comment above it. Whenever a comment references another Azure or Entra resource, always format it as `<Azure Resource Type> (<resource-name>)` (for example, `Virtual Network (vnet-alz-conn-prod-cae-001)`, `Subscription (sub-corp-app-prod-001)`, `Management Group (corp)`). Activate `.agents/skills/terraform-eslz-conventions/SKILL.md` whenever creating, modifying, or reviewing Terraform workspaces.
- **Folder Documentation**: Every folder in the ESLZ repository (including every management group, leaf workspace, `lib/` subfolder, and `docs/`) **must** contain a brief `README.md` outlining its purpose. Always create one whenever adding a new folder.
