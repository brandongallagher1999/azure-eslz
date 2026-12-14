# Decommissioned (`management-groups/decommissioned`)

Leaf management group used as a quarantine/parking scope for retired subscriptions awaiting retention and final cancellation under deny-all resource policies.

- **Holds**: Frozen/retired subscriptions only (no new Azure resources are provisioned here).
- **ACME Corp Example**: `sub-acme-legacy-billing-prod-001` moved out of `corp` into `decommissioned` prior to subscription cancellation.
