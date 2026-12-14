# Platform Identity (`management-groups/platform/identity`)

Leaf management group workspace for core identity services (AD DS domain controllers, Entra Connect, internal PKI) isolated from application workloads.

- **Holds**: Identity subscription, Network & AD DS Resource Groups, hub-peered Spoke VNet, Subnets, Hub Peering, Identity VMs, Key Vaults, and Managed Identities. *(Tenant-wide Entra ID groups and RBAC live separately in [../../entra-rbac/](../../entra-rbac/README.md).)*
- **ACME Corp Example**: `sub-acme-identity-prod-001` containing `rg-acme-identity-network-prod-cae-001`, `vnet-acme-identity-prod-cae-001`, `snet-adds-prod-cae-001`, and `peer-vnet-acme-identity-prod-cae-001-to-hub`.
