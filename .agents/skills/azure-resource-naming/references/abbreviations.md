# Azure CAF Resource Abbreviations & Naming Rules

Reference matrix aligned with Microsoft's [Cloud Adoption Framework Resource Abbreviations](https://learn.microsoft.com/en-us/azure/cloud-adoption-framework/ready/azure-best-practices/resource-abbreviations) and `Azure/avm-utl-naming/azure`.

## Common ESLZ Abbreviations

| Azure Resource Type | Resource Provider Type | CAF Abbreviation | `avm-utl-naming` Output Key (`names.<key>`) | Scope / Constraints |
| --- | --- | --- | --- | --- |
| Resource Group | `Microsoft.Resources/resourceGroups` | `rg` | `resource_group` | Subscription scope; 1–90 chars |
| Virtual Network | `Microsoft.Network/virtualNetworks` | `vnet` | `virtual_network` | Resource group scope; 2–64 chars |
| Subnet | `Microsoft.Network/virtualNetworks/subnets` | `snet` | `subnet` | Virtual network scope; 1–80 chars |
| Virtual Network Peering | `Microsoft.Network/virtualNetworks/virtualNetworkPeerings` | `peer` | — (use `peer-...`) | Virtual network scope; 1–80 chars |
| Network Security Group | `Microsoft.Network/networkSecurityGroups` | `nsg` | `network_security_group` | Resource group scope; 1–80 chars |
| Route Table | `Microsoft.Network/routeTables` | `rt` | `route_table` | Resource group scope; 1–80 chars |
| Azure Firewall | `Microsoft.Network/azureFirewalls` | `afw` | `firewall` | Resource group scope; 1–80 chars |
| Azure Bastion | `Microsoft.Network/bastionHosts` | `bas` | `bastion_host` | Resource group scope; 1–80 chars |
| Public IP Address | `Microsoft.Network/publicIPAddresses` | `pip` | `public_ip` | Resource group scope; 1–80 chars |
| Private Endpoint | `Microsoft.Network/privateEndpoints` | `pep` | `private_endpoint` | Resource group scope; 2–64 chars |
| Log Analytics Workspace | `Microsoft.OperationalInsights/workspaces` | `log` | `log_analytics_workspace` | Resource group scope (4–63 chars; **use `log-`, not `law-`**) |
| Automation Account | `Microsoft.Automation/automationAccounts` | `aa` | `automation_account` | Resource group scope; 6–50 chars |
| Storage Account | `Microsoft.Storage/storageAccounts` | `st` | `storage_account` | **Global**; 3–24 lowercase alphanumeric only (no hyphens; use `.name_unique`) |
| Key Vault | `Microsoft.KeyVault/vaults` | `kv` | `key_vault` | **Global**; 3–24 alphanumeric/hyphens (use `.name_unique`) |
| User-Assigned Managed Identity | `Microsoft.ManagedIdentity/userAssignedIdentities` | `id` | `user_assigned_identity` | Resource group scope; 3–128 chars |
| Subscription (ALZ Convention) | `Microsoft.Subscription/aliases` | `sub` | — (use `sub-...`) | Tenant / billing scope; 1–64 chars |

## Region Short Codes

| Azure Region | Short Code |
| --- | --- |
| `canadaeast` *(Primary)* | `cae` |
| `canadacentral` | `cac` |
| `eastus` | `eus` |
| `eastus2` | `eus2` |
| `centralus` | `cus` |
| `westus2` | `wus2` |
| `westus3` | `wus3` |
| `westeurope` | `weu` |
| `northeurope` | `neu` |
| `uksouth` | `uks` |
| `australiaeast` | `aue` |
