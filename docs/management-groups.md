# Management Groups & Tenant RBAC Architecture (ACME Corp Walkthrough)

This guide explains how tenant-level identity/RBAC (`entra-rbac/`) separates from the Azure Management Group hierarchy (`management-groups/`), what each management group is for, which Azure resources live inside it, and how **ACME Corp** (`acme`) deploying in **Canada East** (`canadaeast` / `cae`) names its resources.

## 0. Tenant-Wide Entra ID & RBAC (`entra-rbac/` — Separate from Management Groups)

- **Purpose**: Manages tenant-plane Microsoft Entra ID objects and Azure RBAC assignments across management groups and subscriptions. Kept outside `management-groups/` because Entra ID security groups, service principals, and directory roles live at the Entra tenant plane rather than inside an ARM management group.
- **Azure / Entra Resources Held**: Entra ID security groups, service principals / OIDC federated identities, Entra ID directory role assignments, and ARM role assignments (`Owner`, `Network Contributor`, `Security Reader`, `Contributor`).
- **ACME Corp Example**:
  - `grp-acme-platform-admins-prod` -> `Owner` on `platform`
  - `grp-acme-network-admins-prod` -> `Network Contributor` on `connectivity`
  - `grp-acme-security-readers-prod` -> `Security Reader` on Tenant Root
  - `grp-acme-corp-contributors-prod` -> `Contributor` on `corp`

## 1. Root Management Group (`tenant-root/`)

- **Purpose**: Tenant-wide ARM governance root for ACME Corp. Establishes the management group tree, baseline security/compliance Azure Policies (allowed regions, Defender for Cloud, Azure Monitor Agent log shipping), and custom RBAC definitions.
- **Azure Resources Held**: Management groups, policy definitions, policy set definitions (initiatives), policy assignments, policy managed identities, and custom role definitions. No application workloads live here.
- **ACME Corp Example**: Top-level root architecture (`alz`) governing child groups `platform`, `landing-zones`, `sandbox`, and `decommissioned`.

## 2. Platform (`management-groups/platform/`)

Groups ACME Corp's shared core infrastructure so central platform teams can operate observability, networking, and domain identity independently from application teams.

### `platform/management/` (`management`)
- **Purpose**: Centralized logging, monitoring, automation, and security operations for every ACME Corp subscription.
- **Azure Resources Held**: Management subscription, Resource Group, Log Analytics Workspace, Automation Account, Data Collection Rules (Change Tracking, VM Insights, Defender for SQL), User-Assigned Managed Identities, and optional Microsoft Sentinel onboarding.
- **ACME Corp Example**:
  - Subscription: `sub-acme-mgmt-prod-001`
  - Resource Group: `rg-acme-mgmt-prod-cae-001`
  - Log Analytics Workspace: `log-acme-mgmt-prod-cae-001`
  - Automation Account: `aa-acme-mgmt-prod-cae-001`

### `platform/connectivity/` (`connectivity`)
- **Purpose**: Shared enterprise network hub routing and inspecting traffic between ACME Corp's on-premises offices, the internet, and Azure spoke VNets.
- **Azure Resources Held**: Connectivity subscription, Hub Resource Group, Hub Virtual Network, Azure Firewall and Firewall Policy, Azure Bastion, VPN/ExpressRoute Virtual Network Gateways, Private DNS Zones (`privatelink.*`), Route Tables, and Public IP Addresses.
- **ACME Corp Example**:
  - Subscription: `sub-acme-conn-prod-001`
  - Resource Group: `rg-acme-conn-prod-cae-001`
  - Hub VNet: `vnet-acme-conn-prod-cae-001`
  - Firewall / Bastion: `afw-hub-cae-001`, `bas-hub-cae-001`

### `platform/identity/` (`identity`)
- **Purpose**: Dedicated platform boundary for ACME Corp's core ARM identity infrastructure (Active Directory Domain Services VMs, Entra Connect / Cloud Sync servers, internal PKI) isolated from application workloads. *(Tenant-wide Entra groups and RBAC live separately in `entra-rbac/`.)*
- **Azure Resources Held**: Identity subscription, Network and AD DS Resource Groups, Hub-peered Spoke VNet, AD DS Subnets, Hub Peering, Domain Controller VMs, Key Vaults, and Managed Identities.
- **ACME Corp Example**:
  - Subscription: `sub-acme-identity-prod-001`
  - Resource Groups: `rg-acme-identity-network-prod-cae-001`, `rg-acme-identity-adds-prod-cae-001`
  - Spoke VNet & Subnet: `vnet-acme-identity-prod-cae-001`, `snet-adds-prod-cae-001`
  - Peering: `peer-vnet-acme-identity-prod-cae-001-to-hub`

## 3. Landing Zones (`management-groups/landing-zones/`)

Groups ACME Corp's workload/application subscriptions, separated by network connectivity model and exposure profile.

### `landing-zones/corp/` (`corp`)
- **Purpose**: Internal/hybrid enterprise workloads (for example, ACME Corp's ERP platform, internal HR/payroll APIs, or reporting databases) that need private connectivity to the hub VNet and on-premises datacenters, with direct public internet ingress denied by policy.
- **Azure Resources Held**: Workload subscriptions, Network and Workload Resource Groups, Hub-peered Spoke VNets, Application/Data Subnets, Hub Peerings, Network Security Groups, Private Endpoints, VMs/AKS/App Services, Azure SQL, Key Vaults, and Storage Accounts.
- **ACME Corp Example** *(ACME ERP workload)*:
  - Subscription: `sub-acme-erp-prod-001`
  - Resource Groups: `rg-acme-erp-network-prod-cae-001`, `rg-acme-erp-workload-prod-cae-001`
  - Spoke VNet & Subnets: `vnet-acme-erp-prod-cae-001`, `snet-app-prod-cae-001`, `snet-data-prod-cae-001`
  - Peering: `peer-vnet-acme-erp-prod-cae-001-to-hub`
  - Workload Resources: `kv-acme-erp-prod-cae-001`, `stacmeerpprodcae001`, `pep-acme-erp-sql-prod-cae-001`

### `landing-zones/online/` (`online`)
- **Purpose**: Public/internet-facing applications (for example, ACME Corp's public e-commerce storefront or customer portal) that are isolated from corporate internal networks by default.
- **Azure Resources Held**: Workload subscriptions, Network and Workload Resource Groups, Standalone Edge VNets, Web/App Subnets, Application Gateways / Azure Front Door, App Services / Container Apps, Key Vaults, and Storage Accounts.
- **ACME Corp Example** *(ACME public storefront)*:
  - Subscription: `sub-acme-shop-prod-001`
  - Resource Groups: `rg-acme-shop-network-prod-cae-001`, `rg-acme-shop-workload-prod-cae-001`
  - Edge VNet & Subnet: `vnet-acme-shop-prod-cae-001`, `snet-web-prod-cae-001`
  - Workload Resources: `agw-acme-shop-prod-cae-001`, `stacmeshopprodcae001`

## 4. Sandbox (`management-groups/sandbox/`)

- **Purpose**: Isolated experimentation, learning, and proof-of-concept subscriptions for ACME Corp developers. Policies block hub peering so sandbox experiments cannot reach production/corporate networks, while budgets control spend.
- **Azure Resources Held**: `DevTest` subscriptions, Playground Resource Groups, Isolated VNets, Subnets, and short-lived test compute/storage/AI resources.
- **ACME Corp Example** *(ACME ML R&D sandbox)*:
  - Subscription: `sub-acme-ml-sbx-001`
  - Resource Group: `rg-acme-ml-sbx-cae-001`
  - Isolated VNet & Subnet: `vnet-acme-ml-sbx-cae-001`, `snet-default-sbx-cae-001`

## 5. Decommissioned (`management-groups/decommissioned/`)

- **Purpose**: Quarantine/parking scope for retired ACME Corp subscriptions awaiting audit retention and final cancellation. Deny-all resource creation policies prevent new deployments or unexpected spend.
- **Azure Resources Held**: Frozen/retired subscriptions only; no new resources are created.
- **ACME Corp Example**: `sub-acme-legacy-billing-prod-001` moved from `corp` to `decommissioned` prior to subscription cancellation.
