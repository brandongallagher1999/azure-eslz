# azure-eslz

Enterprise-Scale Azure Landing Zone (ESLZ) builder built with **Terraform** and **Azure Verified Modules (AVM)**.

This repository mirrors the **Azure Management Group hierarchy** directly in its folder layout. Each **leaf management group** contains its own standalone Terraform workspace (with its own remote state) that directly composes official Azure Verified Modules inside `main.tf`—no `.tfvars` files or custom wrapper modules are used.

## Management Group Layout

```mermaid
flowchart TD
    Root["tenant-root/<br/>(avm-ptn-alz: MG Tree & Policies)"] --> Platform["management-groups/platform/"]
    Root --> LandingZones["management-groups/landing-zones/"]
    Root --> Sandbox["management-groups/sandbox/<br/>(avm-ptn-alz-sub-vending + avm-res-network-virtualnetwork)"]
    Root --> Decommissioned["management-groups/decommissioned/"]

    Entra["entra-rbac/<br/>(azuread + avm-res-authorization-roleassignment)"] -. "RBAC across MGs" .-> Root

    Platform --> Mgmt["management/<br/>(avm-ptn-alz-management)"]
    Platform --> Conn["connectivity/<br/>(avm-ptn-alz-connectivity-hub-and-spoke-vnet)"]
    Platform --> Identity["identity/<br/>(avm-ptn-alz-sub-vending + avm-res-network-virtualnetwork)"]

    LandingZones --> Corp["corp/<br/>(avm-ptn-alz-sub-vending + avm-res-network-virtualnetwork)"]
    LandingZones --> Online["online/<br/>(avm-ptn-alz-sub-vending + avm-res-network-virtualnetwork)"]
```

### Folder Structure

```text
azure-eslz/
├── .agents/
│   └── skills/
│       └── azure-resource-naming/            # Antigravity skill & CAF abbreviation reference
├── .github/
│   └── workflows/
│       └── terraform-ci.yml                  # Format & validate checks across all MG workspaces
├── docs/
│   ├── management-groups.md                  # What each MG & entra-rbac holds + ACME Corp walkthrough
│   └── naming-convention.md                  # Azure CAF resource naming standard & conventions
├── entra-rbac/                               # Separate tenant-plane Entra ID groups & ARM RBAC assignments
├── lib/                                      # Custom ALZ library extensions (archetypes & policy definitions)
├── tenant-root/                              # Root ALZ MG hierarchy & policies (Azure/avm-ptn-alz/azurerm)
├── AGENTS.md                                 # Always-on workspace rules (CAF naming & HCL conventions)
└── management-groups/                        # Mirrors the Azure Management Group hierarchy (leaf workspaces only)
    ├── platform/
    │   ├── management/                       # Leaf MG: Log Analytics, Automation, DCRs
    │   ├── connectivity/                     # Leaf MG: Hub-and-spoke VNet topology
    │   └── identity/                         # Leaf MG: Identity subscription + spoke VNet
    ├── landing-zones/
    │   ├── corp/                             # Leaf MG: Corporate subscriptions + hub-peered spoke VNets
    │   └── online/                           # Leaf MG: Internet-facing subscriptions + edge VNets
    ├── sandbox/                              # Leaf MG: Sandbox subscriptions + isolated VNets
    └── decommissioned/                       # Leaf MG: Documentation for retired subscriptions
```

### Azure Verified Modules Used

| Scope | Module(s) | Purpose |
| --- | --- | --- |
| `entra-rbac/` | [`Azure/avm-res-authorization-roleassignment/azurerm`](https://registry.terraform.io/modules/Azure/avm-res-authorization-roleassignment/azurerm) + `hashicorp/azuread` | Manages tenant-wide Entra ID security groups and assigns Azure RBAC across management groups/subscriptions separately from the MG tree. |
| `tenant-root/` | [`Azure/avm-ptn-alz/azurerm`](https://registry.terraform.io/modules/Azure/avm-ptn-alz/azurerm) | Creates the management group hierarchy, ALZ policy definitions/assignments, and custom RBAC roles. |
| `management-groups/platform/management/` | [`Azure/avm-ptn-alz-management/azurerm`](https://registry.terraform.io/modules/Azure/avm-ptn-alz-management/azurerm) | Deploys Log Analytics workspace, Automation Account, Data Collection Rules, and optional Sentinel. |
| `management-groups/platform/connectivity/` | [`Azure/avm-ptn-alz-connectivity-hub-and-spoke-vnet/azurerm`](https://registry.terraform.io/modules/Azure/avm-ptn-alz-connectivity-hub-and-spoke-vnet/azurerm) | Deploys hub-and-spoke virtual network(s), gateways, firewall, and DNS resources. |
| `management-groups/.../{identity,corp,online,sandbox}/` | [`Azure/avm-ptn-alz-sub-vending/azure`](https://registry.terraform.io/modules/Azure/avm-ptn-alz-sub-vending/azure) + [`Azure/avm-res-network-virtualnetwork/azurerm`](https://registry.terraform.io/modules/Azure/avm-res-network-virtualnetwork/azurerm) | Subscription modules create subscriptions, place them in the leaf MG, and create resource groups; VNet modules reference `module.sub_<name>.resource_group_resource_ids[...]` via `parent_id` so each VNet deploys directly into its subscription's resource group. |
| All resource workspaces | [`Azure/avm-utl-naming/azure`](https://registry.terraform.io/modules/Azure/avm-utl-naming/azure) | Generates Microsoft CAF-compliant names (`<abbrev>-<workload>-<environment>-<region>-<instance>`) for every resource and module. |

## What Each Management Group & Entra Scope Holds (ACME Corp Example)

Imagine **ACME Corp** (`acme`) deploying its Azure estate in **Canada East** (`canadaeast` / `cae`). Tenant-wide Entra ID & RBAC (`entra-rbac/`) sits outside the management group hierarchy, while each management group enforces distinct governance/networking policies and owns a specific set of Azure resources (see [docs/management-groups.md](docs/management-groups.md) for the full walkthrough):

| Scope / Management Group | Purpose | Azure / Entra Resources Held | ACME Corp Naming Examples |
| --- | --- | --- | --- |
| **`entra-rbac/`** *(Separate from MGs)* | Tenant-plane identity governance & RBAC bindings across management groups/subscriptions. | Entra ID security groups, service principals/OIDC apps, Entra directory roles, ARM RBAC role assignments. | `grp-acme-platform-admins-prod`, `grp-acme-network-admins-prod`, `grp-acme-security-readers-prod`, `grp-acme-corp-contributors-prod` |
| **`tenant-root/`** *(Root / `acme`)* | Top-level tenant ARM governance scope; applies enterprise-wide guardrails and builds the MG tree. | Management groups, Azure Policy definitions/initiatives, policy assignments, policy managed identities, custom RBAC roles. | `platform`, `landing-zones`, `corp`, `online`, `sandbox`, `decommissioned` |
| **`platform/`** | Intermediate grouping for ACME's shared foundation services. | Child management groups (`management`, `connectivity`, `identity`) and platform-wide policies. | — |
| **`platform/management/`** | Centralized observability, automation, and security logging across all ACME subscriptions. | Management subscription, Resource Group, Log Analytics Workspace, Automation Account, AMA Data Collection Rules, optional Sentinel. | `sub-acme-mgmt-prod-001`, `rg-acme-mgmt-prod-cae-001`, `log-acme-mgmt-prod-cae-001`, `aa-acme-mgmt-prod-cae-001` |
| **`platform/connectivity/`** | Shared enterprise network hub inspecting traffic and connecting ACME branches/on-prem to Azure spokes. | Connectivity subscription, Hub RG, Hub VNet, Azure Firewall + Policy, Azure Bastion, VPN/ER Gateways, Private DNS Zones, Route Tables, Public IPs. | `sub-acme-conn-prod-001`, `rg-acme-conn-prod-cae-001`, `vnet-acme-conn-prod-cae-001`, `afw-hub-cae-001`, `bas-hub-cae-001` |
| **`platform/identity/`** | Isolated platform scope for ACME's core ARM identity services (AD DS domain controllers, Entra Connect, internal PKI). | Identity subscription, Network & AD DS RGs, Hub-peered Spoke VNet, Subnets, Hub Peering, Identity VMs, Key Vaults, Managed Identities. | `sub-acme-identity-prod-001`, `rg-acme-identity-network-prod-cae-001`, `vnet-acme-identity-prod-cae-001`, `snet-adds-prod-cae-001`, `peer-vnet-acme-identity-prod-cae-001-to-hub` |
| **`landing-zones/`** | Intermediate grouping for ACME's application workloads under standardized compliance policies. | Child management groups (`corp`, `online`) and workload governance policies. | — |
| **`landing-zones/corp/`** | Internal/hybrid ACME business apps (e.g., ERP, Finance APIs) needing private access to the hub and on-prem; public ingress restricted. | App subscriptions, Network & Workload RGs, Hub-peered Spoke VNets, Subnets, Hub Peerings, Private Endpoints, NSGs, VMs/AKS/SQL/Storage. | `sub-acme-erp-prod-001`, `rg-acme-erp-network-prod-cae-001`, `rg-acme-erp-workload-prod-cae-001`, `vnet-acme-erp-prod-cae-001`, `snet-app-prod-cae-001`, `stacmeerpprodcae001` |
| **`landing-zones/online/`** | Internet-facing ACME products (e.g., public e-commerce web storefront) isolated from private corporate/on-prem routing by default. | App subscriptions, Network & Workload RGs, Edge VNets, Subnets, App Services/Containers, Application Gateways, Key Vaults, Storage. | `sub-acme-shop-prod-001`, `rg-acme-shop-network-prod-cae-001`, `vnet-acme-shop-prod-cae-001`, `snet-web-prod-cae-001`, `stacmeshopprodcae001` |
| **`sandbox/`** | Isolated R&D/experimentation scope for ACME engineers with relaxed policies and no hub/corporate network peering. | Sandbox subscriptions (`DevTest`), Playground RGs, Isolated VNets, Subnets, temporary test compute/storage. | `sub-acme-ml-sbx-001`, `rg-acme-ml-sbx-cae-001`, `vnet-acme-ml-sbx-cae-001`, `snet-default-sbx-cae-001` |
| **`decommissioned/`** | Parking scope for retired ACME subscriptions awaiting retention/cancellation under deny-all policies. | Frozen/retired subscriptions only (no new Azure resources deployed). | `sub-acme-legacy-billing-prod-001` (moved here prior to cancellation) |

## Design Conventions

- **Pure HCL in `main.tf`**: All workspace inputs and resource definitions live directly in each workspace's `main.tf`—no `.tfvars` files.
- **Direct AVM Composition**: Each leaf management group workspace composes AVM modules directly rather than hiding them behind custom wrappers. Downstream resource modules (such as `Azure/avm-res-network-virtualnetwork/azurerm`) reference the subscription module's outputs (`parent_id = module.sub_<name>.resource_group_resource_ids["network"]`) so target subscription and resource group placement flow natively through Terraform's dependency graph.
- **Microsoft CAF Naming Convention**: Every resource and module uses `Azure/avm-utl-naming/azure` (and `sub-` / `peer-` CAF patterns for scopes outside `avm-utl-naming`). See [docs/naming-convention.md](docs/naming-convention.md) for the full specification.

## Prerequisites

- **Terraform** `>= 1.12, < 2.0`
- **Azure CLI** (`az`) or OIDC / Service Principal credentials for CI/CD (with `ARM_SUBSCRIPTION_ID` set for `azurerm` v4 in leaf workspaces)
- **Remote State Storage**: Update `backend.tf` in each workspace (`management-groups/` and each leaf MG directory) so every management group workspace maintains isolated state.

## Deployment Order

1. **Management Group Hierarchy & Policies (`tenant-root/`)**
   Edit `tenant-root/main.tf` as needed, then run:
   ```bash
   cd tenant-root
   terraform init && terraform plan -out=tfplan && terraform apply tfplan
   ```
2. **Platform Leaf Workspaces (`platform/management/`, `platform/connectivity/`, `platform/identity/`)**
   Update the subscription IDs and resource definitions in each `main.tf`, deploying `platform/management` and `platform/connectivity` first:
   ```bash
   cd management-groups/platform/management
   terraform init && terraform plan -out=tfplan && terraform apply tfplan
   ```
   *(Optional)* Copy the `log_analytics_workspace_id` and `data_collection_rule_ids` outputs into `tenant-root/main.tf` and re-apply `tenant-root/` to bind AMA/Log Analytics policy defaults.
3. **Workload Leaf Workspaces (`landing-zones/corp/`, `landing-zones/online/`, `sandbox/`)**
   Add `module "sub_<name>"` and `module "vnet_<name>"` blocks directly in each leaf workspace's `main.tf`:
   ```bash
   cd management-groups/landing-zones/corp
   terraform init && terraform plan -out=tfplan && terraform apply tfplan
   ```

4. **Entra ID & Tenant RBAC (`entra-rbac/`)**
   Once the management groups exist, deploy Entra ID security groups and RBAC bindings across management groups from the separate `entra-rbac/` workspace:
   ```bash
   cd entra-rbac
   terraform init && terraform plan -out=tfplan && terraform apply tfplan
   ```

## Adding a New Management Group

To extend the hierarchy (for example, adding `landing-zones/pci/`):
1. Define the child management group in a custom archetype/architecture under [lib/](lib/README.md) and set `enable_custom_library = true` in `tenant-root/main.tf`.
2. Create a matching folder `management-groups/landing-zones/pci/` using `corp/` as a template (`subscription_management_group_id = "pci"` in `main.tf` and a dedicated state key in `backend.tf`).
3. Add `management-groups/landing-zones/pci` to the CI matrix in [.github/workflows/terraform-ci.yml](.github/workflows/terraform-ci.yml).
