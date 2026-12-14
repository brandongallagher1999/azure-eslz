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

- **No `.tfvars` Files**: All workspace configuration, locals, and module calls must live inside `.tf` files (`main.tf`) using pure HCL. Never introduce `.tfvars` or `.tfvars.example` files.
- **Repeatable Values in `locals`**: Keep repeatable workspace settings—such as `location`, `region_short`, `workload`, `environment`, `instance`, `enable_telemetry`, `tags`, `billing_scope`, address spaces, and resource provider maps—in `locals` at the top of `main.tf` and pass `tags = local.tags` to every resource and module that supports tagging.
- **Management-Group-Mirrored Layout**: Each leaf management group under `management-groups/` is a standalone Terraform workspace scoped to that management group.
- **Direct AVM Composition**: Compose official Azure Verified Modules directly in `main.tf` (for example, `Azure/avm-res-network-virtualnetwork/azurerm` referencing `module.sub_<name>.resource_group_resource_ids[...]`) rather than hiding modules behind custom wrapper abstractions.
- **Folder Documentation**: Every folder in the ESLZ repository (including every management group, leaf workspace, `lib/` subfolder, and `docs/`) **must** contain a brief `README.md` outlining its purpose. Always create one whenever adding a new folder.
