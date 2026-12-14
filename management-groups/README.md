# Management Groups (`management-groups`)

Mirrors ACME Corp's Azure Management Group hierarchy. Each **leaf management group** contains its own standalone Terraform workspace to deploy platform resources or vend workload subscriptions.

*(The Terraform workspace that creates the management group hierarchy and policies lives separately in [../tenant-root/](../tenant-root/README.md).)*

- [`platform/`](platform/README.md) — Shared foundation (`management/`, `connectivity/`, `identity/`)
- [`landing-zones/`](landing-zones/README.md) — Application workloads (`corp/`, `online/`)
- [`sandbox/`](sandbox/README.md) — Isolated R&D and `DevTest` subscriptions
- [`decommissioned/`](decommissioned/README.md) — Quarantine scope for retired subscriptions
