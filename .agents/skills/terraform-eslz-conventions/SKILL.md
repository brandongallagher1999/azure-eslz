---
name: terraform-eslz-conventions
description: >-
  Use this skill whenever creating, modifying, or reviewing Terraform workspaces,
  subscriptions, modules, resources, or data sources in this Azure ESLZ
  repository to enforce file layout (locals.tf, shared.tf, sub-*.tf), dual
  commented backend blocks, in-workspace subscription creation, and mandatory
  explanatory comments on every block.
---

# Azure ESLZ Terraform Authoring Conventions

All Terraform workspaces in this repository must follow these structural, backend, and documentation rules so every workspace is modular, self-explanatory, and free of pre-existing subscription assumptions.

## 1. Mandatory Block Comments

Every `module` block **must** use the following brief two-line formatted comment directly above it:

```hcl
# Resources: <Comma-separated list of major Azure resources created, or "None (CAF naming utility)">
# Purpose:   <Brief one-line explanation of what the module does>
module "example" {
```

- List all major Azure resources the module creates as configured (for example, `Subscription Alias, Management Group Association, Resource Provider Registrations, Resource Groups` or `Virtual Network, Subnets, Virtual Network Peerings`).
- Keep both lines brief and single-line so files remain easy to scan.
- **Resource References in Comments**: Whenever a comment refers to another Azure or Entra resource, always write the Azure resource type followed by the resource name in parentheses—for example: `Virtual Network (vnet-alz-conn-prod-cae-001)`, `Subscription (sub-corp-app-prod-001)`, `Management Group (corp)`, `Resource Group (rg-alz-conn-prod-cae-001)`.

Every other top-level `resource`, `data`, `provider`, `locals`, and `output` block **must** also have a brief `#` comment directly above it explaining what it does and what it is for.

## 2. Workspace File Layout (No `main.tf`, No `outputs.tf`)

Across **all** workspaces (`entra-rbac/`, `tenant-root/`, and every leaf workspace under `management-groups/...`):

1. **No `main.tf` and No `outputs.tf`**: Never create `main.tf` or `outputs.tf` in any workspace.
2. **`locals.tf`**: Place workspace-wide `locals` in `locals.tf`.
3. **`shared.tf`**: Place any shared workspace resources, `data` sources (such as `terraform_remote_state` or client config lookups), and non-subscription modules/outputs in `shared.tf`.
4. **`sub-<workload>-<environment>-<instance>.tf`**: In leaf management group workspaces, place each subscription, its subscription-scoped `locals`, naming modules, `avm-ptn-alz-sub-vending`, downstream resource modules, subscription-aliased providers, AND subscription-scoped `output` blocks (`sub_<name>_*`) inside its dedicated `sub-*.tf` file.
5. **Namespace Everything in `sub-*.tf`**: Prefix all locals, modules, provider aliases, and outputs in `sub-*.tf` with the subscription slug so multiple subscription files coexist without collisions.
6. **Pure HCL Only**: Never introduce `.tfvars` or `.tfvars.example` files.

## 3. Dual Commented Backend Blocks (`backend.tf`)

Every workspace's `backend.tf` **must** provide commented equivalent configuration blocks for **both** supported remote-state options so operators can uncomment their preferred backend:

1. **Azure Storage Account (`backend "azurerm"`)** with `resource_group_name`, `storage_account_name`, `container_name`, `key`, and `use_oidc = true`.
2. **HCP Terraform / Terraform Cloud (`cloud`)** with `organization` and `workspaces { name = "eslz-<workspace>" }`.

## 4. Never Assume Pre-Existing Subscriptions

Never ask for, prompt for, or hardcode a `subscription_id` anywhere in the landing zone repository:

1. Every `sub-*.tf` file must create its own subscription via `Azure/avm-ptn-alz-sub-vending/azure` (`subscription_alias_enabled = true`).
2. Wire `module.sub_<name>.resource_group_resource_ids[...]` into `azapi`-based AVM modules (via `parent_id`), or wire `module.sub_<name>.subscription_id` into subscription-aliased `azapi` and `azurerm` providers for `azurerm`-backed AVM modules (`avm-ptn-alz-management`, `avm-ptn-alz-connectivity-hub-and-spoke-vnet`, etc.).
3. Reference cross-workspace outputs (such as the hub VNet resource ID) via `data "terraform_remote_state"` in `shared.tf` rather than placeholder resource IDs.

## Verification Checklist

Before finishing any Terraform change:

1. Confirm no `main.tf` or `outputs.tf` files exist in any workspace.
2. Confirm `backend.tf` contains commented equivalent blocks for both `backend "azurerm"` and `cloud`.
3. Confirm every `module` block has the `# Resources:` + `# Purpose:` comment above it, every `resource`, `data`, `provider`, `locals`, and `output` block has a brief `#` comment above it, and all resource references in comments use `<Azure Resource Type> (<resource-name>)`.
4. Confirm no hardcoded or placeholder `subscription_id` values exist anywhere in `.tf` files.
5. Run `terraform fmt -check -recursive`, `terraform init -backend=false`, and `terraform validate` in every modified workspace.
