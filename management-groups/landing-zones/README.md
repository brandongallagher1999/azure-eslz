# Landing Zones Management Group (`landing-zones`)

Intermediate management group for application and line-of-business workload subscriptions, separated by network connectivity model:

- [`corp/`](corp/) — Internal/hybrid workloads with private hub peering (e.g., `sub-acme-erp-prod-001`, `vnet-acme-erp-prod-cae-001`).
- [`online/`](online/) — Public/internet-facing workloads isolated from corporate networks (e.g., `sub-acme-shop-prod-001`, `vnet-acme-shop-prod-cae-001`).
