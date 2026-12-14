# Platform Management Group (`platform`)

Intermediate management group grouping ACME Corp's shared foundation services under stricter central platform controls.

- [`management/`](management/) — Centralized logging & automation (`sub-acme-mgmt-prod-001`, `log-acme-mgmt-prod-cae-001`).
- [`connectivity/`](connectivity/) — Shared hub networking & firewall (`sub-acme-conn-prod-001`, `vnet-acme-conn-prod-cae-001`).
- [`identity/`](identity/) — ARM identity services & AD DS spoke (`sub-acme-identity-prod-001`, `vnet-acme-identity-prod-cae-001`). Tenant-wide Entra groups & RBAC live separately in [../../entra-rbac/](../../entra-rbac/README.md).
