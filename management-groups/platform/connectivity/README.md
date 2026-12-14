# Platform Connectivity (`management-groups/platform/connectivity`)

Leaf management group workspace for shared enterprise hub networking connecting on-premises sites and Azure spokes.

- **Holds**: Connectivity subscription, Hub Resource Group, Hub VNet, Azure Firewall + Policy, Azure Bastion, VPN/ExpressRoute Gateways, Private DNS Zones, Route Tables, and Public IPs.
- **ACME Corp Example**: `sub-acme-conn-prod-001` containing `rg-acme-conn-prod-cae-001`, `vnet-acme-conn-prod-cae-001`, `afw-hub-cae-001`, and `bas-hub-cae-001`.
