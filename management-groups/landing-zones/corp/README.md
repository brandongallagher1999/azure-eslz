# Corporate Landing Zones (`management-groups/landing-zones/corp`)

Leaf management group workspace for internal/hybrid corporate workloads requiring private connectivity to the platform hub and on-premises networks (with public internet ingress restricted).

- **Holds**: Workload subscriptions, Network & Workload Resource Groups, hub-peered Spoke VNets, Subnets, Hub Peerings, Private Endpoints, NSGs, VMs/AKS/SQL, Key Vaults, and Storage Accounts.
- **ACME Corp Example**: `sub-acme-erp-prod-001` containing `rg-acme-erp-network-prod-cae-001`, `rg-acme-erp-workload-prod-cae-001`, `vnet-acme-erp-prod-cae-001`, `snet-app-prod-cae-001`, `peer-vnet-acme-erp-prod-cae-001-to-hub`, and `stacmeerpprodcae001`.
