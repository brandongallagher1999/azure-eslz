# Azure Resource Naming Convention

This repository enforces Microsoft's [Cloud Adoption Framework (CAF) resource naming and tagging guidance](https://learn.microsoft.com/en-us/azure/cloud-adoption-framework/ready/azure-best-practices/resource-naming) across every Terraform workspace, module, and resource.

## Standard Naming Structure

All resources follow a consistent, lowercase, hyphen-delimited structure (with hyphens omitted automatically by `Azure/avm-utl-naming/azure` for services that disallow them, such as Storage Accounts):

```text
<abbrev>-<workload>-<environment>-<region>-<instance>
```

| Segment | Purpose | Examples |
| --- | --- | --- |
| `<abbrev>` | Official Microsoft CAF abbreviation | `rg`, `vnet`, `snet`, `log`, `aa`, `nsg`, `kv`, `st`, `id` |
| `<workload>` | Platform capability or application code | `alz-mgmt`, `alz-conn`, `identity`, `corp-app`, `online-web`, `sbx-team` |
| `<environment>` | Lifecycle stage | `prod`, `nonprod`, `stg`, `qa`, `dev`, `sbx`, `plt` |
| `<region>` | Short Azure region identifier | `cae` (`canadaeast`), `cac` (`canadacentral`), `eus2` (`eastus2`), `weu` (`westeurope`) |
| `<instance>` | 3-digit instance counter | `001`, `002` |

## Automated Enforcement with `Azure/avm-utl-naming/azure`

<p align="center">
  <img src="diagrams/caf-naming-flow.svg" alt="CAF Naming Composition Flow" />
</p>

<details>
<summary>Mermaid source (uses official Azure Public Service Icons + Iconify)</summary>

```mermaid
flowchart LR
    Locals@{ img: "data:image/svg+xml;base64,PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHdpZHRoPSIxZW0iIGhlaWdodD0iMWVtIiB2aWV3Qm94PSIwIDAgMzIgMzIiPjxwYXRoIGZpbGw9IiM4MTNjZjMiIGQ9Im0xMi4wNDIgNi44NThsOC4wMjkgNC41OXY5LjAxNGwtOC4wMjktNC41OTR6TTIwLjUgMjAuNDE1bDcuOTU5LTQuNTc1VjYuODg3TDIwLjUgMTEuNDI5ek0zLjU0MSAxMS4wMWw4LjAzIDQuNTg5VjYuNTlMMy41NDEgMnptOC41MDEgMTQuNEwyMC4wNzEgMzB2LTkuMDQzbC04LjAyOS00LjU4OXoiLz48L3N2Zz4=", label: "Workspace Settings<br/>(Workload, Environment, Region, Instance)", pos: "b", w: 48, h: 48, constraint: "on" }
    Naming@{ img: "data:image/svg+xml;base64,PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHdpZHRoPSIxZW0iIGhlaWdodD0iMWVtIiB2aWV3Qm94PSIwIDAgMTI4IDEyOCI+PGcgZmlsbC1ydWxlPSJldmVub2RkIj48cGF0aCBmaWxsPSIjNWM0ZWU1IiBkPSJNNzcuOTQxIDQ0LjV2MzYuODM2TDQ2LjMyNCA2Mi45MThWMjYuMDgyem0wIDAiLz48cGF0aCBmaWxsPSIjNDA0MGIyIiBkPSJtODEuNDEgODEuMzM2bDMxLjYzMy0xOC40MThWMjYuMDgyTDgxLjQxIDQ0LjV6bTAgMCIvPjxwYXRoIGZpbGw9IiM1YzRlZTUiIGQ9Ik0xMS4yNDIgNDIuMzZMNDIuODYgNjAuNzc2VjIzLjk0MUwxMS4yNDIgNS41MjN6bTY2LjY5OSA0My4wMTVMNDYuMzI0IDY2Ljk1N3YzNi44MmwzMS42MTcgMTguNDE4em0wIDAiLz48L2c+PC9zdmc+", label: "Azure Naming Module<br/>(CAF Prefix & Suffix Builder)", pos: "b", w: 48, h: 48, constraint: "on" }
    Sub@{ img: "data:image/svg+xml;base64,PHN2ZyBpZD0iYSIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIiB3aWR0aD0iMTgiIGhlaWdodD0iMTgiIHZpZXdCb3g9IjAgMCAxOCAxOCI+PGRlZnM+PHJhZGlhbEdyYWRpZW50IGlkPSJiIiBjeD0iLTM2LjYzIiBjeT0iMTcuMTIiIHI9IjExLjE4IiBncmFkaWVudFRyYW5zZm9ybT0idHJhbnNsYXRlKDQxLjg4IC03LjQpIHNjYWxlKDAuOTQgMC45NCkiIGdyYWRpZW50VW5pdHM9InVzZXJTcGFjZU9uVXNlIj48c3RvcCBvZmZzZXQ9IjAuMjciIHN0b3AtY29sb3I9IiNmZmQ3MGYiLz48c3RvcCBvZmZzZXQ9IjAuNDkiIHN0b3AtY29sb3I9IiNmZmNiMTIiLz48c3RvcCBvZmZzZXQ9IjAuODgiIHN0b3AtY29sb3I9IiNmZWFjMTkiLz48c3RvcCBvZmZzZXQ9IjEiIHN0b3AtY29sb3I9IiNmZWExMWIiLz48L3JhZGlhbEdyYWRpZW50PjwvZGVmcz48cGF0aCBpZD0iYyIgZD0iTTEzLjU2LDcuMTlhMi4wNywyLjA3LDAsMCwwLDAtMi45M2gwTDEwLC42OWEyLjA2LDIuMDYsMCwwLDAtMi45MiwwaDBMMy41Miw0LjI2YTIuMDksMi4wOSwwLDAsMCwwLDIuOTNsMywzYS42MS42MSwwLDAsMSwuMTcuNDF2NS41MmEuNy43LDAsMCwwLC4yLjVsMS4zNSwxLjM1YS40NS40NSwwLDAsMCwuNjYsMGwxLjMxLTEuMzFoMGwuNzctLjc3YS4yNi4yNiwwLDAsMCwwLS4zOGwtLjU1LS41NmEuMjkuMjksMCwwLDEsMC0uNDJsLjU1LS41NmEuMjYuMjYsMCwwLDAsMC0uMzhMMTAuNCwxM2EuMjguMjgsMCwwLDEsMC0uNDFMMTEsMTJhLjI2LjI2LDAsMCwwLDAtLjM4bC0uNzctLjc4di0uMjhabS01LTUuNjRBMS4xOCwxLjE4LDAsMSwxLDcuMzcsMi43MywxLjE3LDEuMTcsMCwwLDEsOC41NCwxLjU1WiIgZmlsbD0idXJsKCNiKSIvPjxwYXRoIGlkPSJkIiBkPSJNNy42MiwxNi4yMWgwQS4yNS4yNSwwLDAsMCw4LDE2VjExLjU1YS4yNy4yNywwLDAsMC0uMTEtLjIyaDBhLjI1LjI1LDAsMCwwLS4zOS4yMlYxNkEuMjcuMjcsMCwwLDAsNy42MiwxNi4yMVoiIGZpbGw9IiNmZjkzMDAiIG9wYWNpdHk9IjAuNzUiLz48cmVjdCBpZD0iZSIgeD0iNS42OSIgeT0iNS40NSIgd2lkdGg9IjUuODYiIGhlaWdodD0iMC42OSIgcng9IjAuMzIiIGZpbGw9IiNmZjkzMDAiIG9wYWNpdHk9IjAuNzUiLz48cmVjdCBpZD0iZiIgeD0iNS42OSIgeT0iNi41NyIgd2lkdGg9IjUuODYiIGhlaWdodD0iMC42OSIgcng9IjAuMzIiIGZpbGw9IiNmZjkzMDAiIG9wYWNpdHk9IjAuNzUiLz48L3N2Zz4=", label: "Azure Subscriptions<br/>(sub-workload-env-instance)", pos: "b", w: 48, h: 48, constraint: "on" }
    Entra@{ img: "data:image/svg+xml;base64,PHN2ZyBpZD0iYSIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIiB3aWR0aD0iMTgiIGhlaWdodD0iMTgiIHZpZXdCb3g9IjAgMCAxOCAxOCI+PGRlZnM+PGxpbmVhckdyYWRpZW50IGlkPSJiIiB4MT0iNi43IiB5MT0iNy4yNiIgeDI9IjYuNyIgeTI9IjE4LjM2IiBncmFkaWVudFVuaXRzPSJ1c2VyU3BhY2VPblVzZSI+PHN0b3Agb2Zmc2V0PSIwLjIyIiBzdG9wLWNvbG9yPSIjMzJkNGY1Ii8+PHN0b3Agb2Zmc2V0PSIxIiBzdG9wLWNvbG9yPSIjMTk4YWIzIi8+PC9saW5lYXJHcmFkaWVudD48bGluZWFyR3JhZGllbnQgaWQ9ImMiIHgxPSI2LjQyIiB5MT0iMS4zMiIgeDI9IjcuMjMiIHkyPSIxMS4zOSIgZ3JhZGllbnRVbml0cz0idXNlclNwYWNlT25Vc2UiPjxzdG9wIG9mZnNldD0iMC4yMiIgc3RvcC1jb2xvcj0iIzMyZDRmNSIvPjxzdG9wIG9mZnNldD0iMSIgc3RvcC1jb2xvcj0iIzE5OGFiMyIvPjwvbGluZWFyR3JhZGllbnQ+PC9kZWZzPjxwYXRoIGQ9Ik0xNy4yMiwxMy45MmEuNzkuNzksMCwwLDAsLjgtLjc5QS4yOC4yOCwwLDAsMCwxOCwxM2MtLjMxLTIuNS0xLjc0LTQuNTQtNC40Ni00LjU0UzkuMzUsMTAuMjIsOS4wNywxM2EuODEuODEsMCwwLDAsLjcyLjg4aDcuNDNaIiBmaWxsPSIjMDA3OGQ0Ii8+PHBhdGggZD0iTTEzLjU1LDkuMDlhMi40NCwyLjQ0LDAsMCwxLTEuMzYtLjRsMS4zNSwzLjUyLDEuMzMtMy40OUEyLjU0LDIuNTQsMCwwLDEsMTMuNTUsOS4wOVoiIGZpbGw9IiNmZmYiIG9wYWNpdHk9IjAuOCIvPjxjaXJjbGUgY3g9IjEzLjU1IiBjeT0iNi41OCIgcj0iMi41MSIgZmlsbD0iIzAwNzhkNCIvPjxwYXRoIGQ9Ik0xMi4xOSwxNi4zNmExLjE5LDEuMTksMCwwLDAsMS4xOS0xLjE5LjY2LjY2LDAsMCwwLDAtLjE0Yy0uNDctMy43NC0yLjYtNi43OC02LjY2LTYuNzhTLjQ0LDEwLjgzLDAsMTVhMS4yLDEuMiwwLDAsMCwxLjA3LDEuMzFoMTEuMVoiIGZpbGw9InVybCgjYikiLz48cGF0aCBkPSJNNi43Nyw5LjE0YTMuNzIsMy43MiwwLDAsMS0yLS42bDIsNS4yNSwyLTUuMjFBMy44MSwzLjgxLDAsMCwxLDYuNzcsOS4xNFoiIGZpbGw9IiNmZmYiIG9wYWNpdHk9IjAuOCIvPjxjaXJjbGUgY3g9IjYuNzQiIGN5PSI1LjM5IiByPSIzLjc1IiBmaWxsPSJ1cmwoI2MpIi8+PC9zdmc+", label: "Entra Security Groups<br/>(grp-org-persona-env)", pos: "b", w: 48, h: 48, constraint: "on" }

    Net@{ img: "data:image/svg+xml;base64,PHN2ZyBpZD0iYSIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIiB3aWR0aD0iMTgiIGhlaWdodD0iMTgiIHZpZXdCb3g9IjAgMCAxOCAxOCI+PGRlZnM+PGxpbmVhckdyYWRpZW50IGlkPSJiIiB4MT0iOS44OCIgeTE9IjguNTkiIHgyPSIxMS41MiIgeTI9IjEwLjIzIiBncmFkaWVudFRyYW5zZm9ybT0idHJhbnNsYXRlKDIuMDMgLTAuNCkgcm90YXRlKC0wLjA4KSIgZ3JhZGllbnRVbml0cz0idXNlclNwYWNlT25Vc2UiPjxzdG9wIG9mZnNldD0iMCIgc3RvcC1jb2xvcj0iIzg2ZDYzMyIvPjxzdG9wIG9mZnNldD0iMSIgc3RvcC1jb2xvcj0iIzVlOTYyNCIvPjwvbGluZWFyR3JhZGllbnQ+PGxpbmVhckdyYWRpZW50IGlkPSJjIiB4MT0iNi4xOCIgeTE9IjguNTkiIHgyPSI3LjgxIiB5Mj0iMTAuMjMiIGdyYWRpZW50VW5pdHM9InVzZXJTcGFjZU9uVXNlIj48c3RvcCBvZmZzZXQ9IjAiIHN0b3AtY29sb3I9IiM4NmQ2MzMiLz48c3RvcCBvZmZzZXQ9IjEiIHN0b3AtY29sb3I9IiM1ZTk2MjQiLz48L2xpbmVhckdyYWRpZW50PjxsaW5lYXJHcmFkaWVudCBpZD0iZCIgeDE9IjIuNDgiIHkxPSI4LjU5IiB4Mj0iNC4xMSIgeTI9IjEwLjIzIiBncmFkaWVudFVuaXRzPSJ1c2VyU3BhY2VPblVzZSI+PHN0b3Agb2Zmc2V0PSIwIiBzdG9wLWNvbG9yPSIjODZkNjMzIi8+PHN0b3Agb2Zmc2V0PSIxIiBzdG9wLWNvbG9yPSIjNWU5NjI0Ii8+PC9saW5lYXJHcmFkaWVudD48L2RlZnM+PGNpcmNsZSBjeD0iMTIuNzQiIGN5PSI4Ljk5IiByPSIxLjE2IiBmaWxsPSJ1cmwoI2IpIi8+PGNpcmNsZSBjeD0iOS4wNCIgY3k9IjkiIHI9IjEuMTYiIGZpbGw9InVybCgjYykiLz48Y2lyY2xlIGN4PSI1LjM0IiBjeT0iOSIgcj0iMS4xNiIgZmlsbD0idXJsKCNkKSIvPjxwYXRoIGQ9Ik0yLjYxLDcuMjhoLjk0YS4zLjMsMCwwLDEsLjMuM3Y2Ljk0YS42LjYsMCwwLDEtLjYuNkgyLjMxYTAsMCwwLDAsMSwwLDBWNy41OGEuMy4zLDAsMCwxLC4zLS4zWiIgdHJhbnNmb3JtPSJ0cmFuc2xhdGUoMTMuMTggMTYuOTMpIHJvdGF0ZSgxMzQuOTIpIiBmaWxsPSIjNTBlNmZmIi8+PHBhdGggZD0iTTIuNTYsMi45MUgzLjVhLjMuMywwLDAsMSwuMy4zdjcuNDNhMCwwLDAsMCwxLDAsMEgyLjg2YS42LjYsMCwwLDEtLjYtLjZWMy4yMWEuMy4zLDAsMCwxLC4zLS4zWiIgdHJhbnNmb3JtPSJ0cmFuc2xhdGUoNS42NiAtMC4xNikgcm90YXRlKDQ0LjkyKSIgZmlsbD0iIzE0OTBkZiIvPjxwYXRoIGQ9Ik0xNC4xNSw3LjI4aC45NGEuNi42LDAsMCwxLC42LjZ2Ni45NGEuMy4zLDAsMCwxLS4zLjNoLS45NGEuMy4zLDAsMCwxLS4zLS4zVjcuMjhhMCwwLDAsMCwxLDAsMFoiIHRyYW5zZm9ybT0idHJhbnNsYXRlKDEyLjMyIC03LjI4KSByb3RhdGUoNDUuMDgpIiBmaWxsPSIjNTBlNmZmIi8+PHBhdGggZD0iTTE0LjgxLDIuOTFoLjk0YTAsMCwwLDAsMSwwLDB2Ny40M2EuMy4zLDAsMCwxLS4zLjNIMTQuNWEuMy4zLDAsMCwxLS4zLS4zVjMuNTFhLjYuNiwwLDAsMSwuNi0uNloiIHRyYW5zZm9ybT0idHJhbnNsYXRlKDMwLjM2IDAuOTkpIHJvdGF0ZSgxMzUuMDgpIiBmaWxsPSIjMTQ5MGRmIi8+PC9zdmc+", label: "Networking Resources<br/>(Virtual Networks, Subnets, Peerings)", pos: "b", w: 48, h: 48, constraint: "on" }
    Sec@{ img: "data:image/svg+xml;base64,PHN2ZyBpZD0iYSIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIiB3aWR0aD0iMTgiIGhlaWdodD0iMTgiIHZpZXdCb3g9IjAgMCAxOCAxOCI+PGRlZnM+PHJhZGlhbEdyYWRpZW50IGlkPSJiIiBjeD0iOSIgY3k9IjkiIHI9IjguNSIgZ3JhZGllbnRVbml0cz0idXNlclNwYWNlT25Vc2UiPjxzdG9wIG9mZnNldD0iMC4xOCIgc3RvcC1jb2xvcj0iIzVlYTBlZiIvPjxzdG9wIG9mZnNldD0iMC41NiIgc3RvcC1jb2xvcj0iIzVjOWZlZSIvPjxzdG9wIG9mZnNldD0iMC42OSIgc3RvcC1jb2xvcj0iIzU1OWNlZCIvPjxzdG9wIG9mZnNldD0iMC43OCIgc3RvcC1jb2xvcj0iIzRhOTdlOSIvPjxzdG9wIG9mZnNldD0iMC44NiIgc3RvcC1jb2xvcj0iIzM5OTBlNCIvPjxzdG9wIG9mZnNldD0iMC45MyIgc3RvcC1jb2xvcj0iIzIzODdkZSIvPjxzdG9wIG9mZnNldD0iMC45OSIgc3RvcC1jb2xvcj0iIzA4N2JkNiIvPjxzdG9wIG9mZnNldD0iMSIgc3RvcC1jb2xvcj0iIzAwNzhkNCIvPjwvcmFkaWFsR3JhZGllbnQ+PHJhZGlhbEdyYWRpZW50IGlkPSJjIiBjeD0iMzguOTUiIGN5PSIxODIuMDciIHI9IjkuODgiIGdyYWRpZW50VHJhbnNmb3JtPSJ0cmFuc2xhdGUoLTI4LjcxIC0xNjMuMjQpIHNjYWxlKDAuOTQgMC45NCkiIGdyYWRpZW50VW5pdHM9InVzZXJTcGFjZU9uVXNlIj48c3RvcCBvZmZzZXQ9IjAuMjciIHN0b3AtY29sb3I9IiNmZmQ3MGYiLz48c3RvcCBvZmZzZXQ9IjAuNDkiIHN0b3AtY29sb3I9IiNmZmNiMTIiLz48c3RvcCBvZmZzZXQ9IjAuODgiIHN0b3AtY29sb3I9IiNmZWFjMTkiLz48c3RvcCBvZmZzZXQ9IjEiIHN0b3AtY29sb3I9IiNmZWExMWIiLz48L3JhZGlhbEdyYWRpZW50PjwvZGVmcz48cGF0aCBpZD0iZCIgZD0iTTksLjVBOC41LDguNSwwLDEsMCwxNy41LDksOC41MSw4LjUxLDAsMCwwLDksLjVaTTksMTYuMzRBNy4zNCw3LjM0LDAsMSwxLDE2LjM0LDksNy4zNCw3LjM0LDAsMCwxLDksMTYuMzRaIiBmaWxsPSJ1cmwoI2IpIi8+PGNpcmNsZSBjeD0iOSIgY3k9IjkiIHI9IjcuMzQiIGZpbGw9IiNmZmYiLz48Zz48cGF0aCBpZD0iZSIgZD0iTTEzLjQ0LDcuMzNhMS44NCwxLjg0LDAsMCwwLDAtMi41OWgwTDEwLjI5LDEuNThhMS44MywxLjgzLDAsMCwwLTIuNTgsMGgwTDQuNTYsNC43NGExLjg0LDEuODQsMCwwLDAsMCwyLjU5TDcuMTgsMTBhLjUxLjUxLDAsMCwxLC4xNS4zNnY0Ljg4YS42My42MywwLDAsMCwuMTguNDRsMS4yLDEuMmEuNDEuNDEsMCwwLDAsLjU4LDBsMS4xNi0xLjE2aDBsLjY4LS42OGEuMjUuMjUsMCwwLDAsMC0uMzRsLS40OS0uNDlhLjI3LjI3LDAsMCwxLDAtLjM3bC40OS0uNDlhLjI1LjI1LDAsMCwwLDAtLjM0bC0uNDktLjQ5YS4yNy4yNywwLDAsMSwwLS4zN2wuNDktLjQ5YS4yNS4yNSwwLDAsMCwwLS4zNGwtLjY4LS42OXYtLjI1Wk05LDIuMzVBMSwxLDAsMCwxLDksNC40MiwxLDEsMCwxLDEsOSwyLjM1WiIgZmlsbD0idXJsKCNjKSIvPjxwYXRoIGlkPSJmIiBkPSJNOC4xOCwxNS4zaDBhLjIzLjIzLDAsMCwwLC4zOC0uMTd2LTRhLjI0LjI0LDAsMCwwLS4xMS0uMmgwYS4yMi4yMiwwLDAsMC0uMzQuMnY0QS4yOC4yOCwwLDAsMCw4LjE4LDE1LjNaIiBmaWxsPSIjZmY5MzAwIiBvcGFjaXR5PSIwLjc1Ii8+PHJlY3QgaWQ9ImciIHg9IjYuNDgiIHk9IjUuNzkiIHdpZHRoPSI1LjE3IiBoZWlnaHQ9IjAuNjEiIHJ4PSIwLjI4IiBmaWxsPSIjZmY5MzAwIiBvcGFjaXR5PSIwLjc1Ii8+PHJlY3QgaWQ9ImgiIHg9IjYuNDgiIHk9IjYuNzgiIHdpZHRoPSI1LjE3IiBoZWlnaHQ9IjAuNjEiIHJ4PSIwLjI4IiBmaWxsPSIjZmY5MzAwIiBvcGFjaXR5PSIwLjc1Ii8+PC9nPjwvc3ZnPg==", label: "Globally Unique Services<br/>(Key Vaults & Storage Accounts)", pos: "b", w: 48, h: 48, constraint: "on" }
    Ops@{ img: "data:image/svg+xml;base64,PHN2ZyBpZD0iYSIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIiB3aWR0aD0iMTgiIGhlaWdodD0iMTgiIHZpZXdCb3g9IjAgMCAxOCAxOCI+PGRlZnM+PGxpbmVhckdyYWRpZW50IGlkPSJiIiB4MT0iNS4yMyIgeTE9IjE3LjQ1IiB4Mj0iNS4yMyIgeTI9IjguMDkiIGdyYWRpZW50VW5pdHM9InVzZXJTcGFjZU9uVXNlIj48c3RvcCBvZmZzZXQ9IjAiIHN0b3AtY29sb3I9IiMxOTg4ZDkiLz48c3RvcCBvZmZzZXQ9IjAuOSIgc3RvcC1jb2xvcj0iIzU0YWVmMCIvPjwvbGluZWFyR3JhZGllbnQ+PGxpbmVhckdyYWRpZW50IGlkPSJjIiB4MT0iMTEuNSIgeTE9IjEyLjQ1IiB4Mj0iMTEuNSIgeTI9IjAuNTUiIGdyYWRpZW50VW5pdHM9InVzZXJTcGFjZU9uVXNlIj48c3RvcCBvZmZzZXQ9IjAiIHN0b3AtY29sb3I9IiMxOThhYjMiLz48c3RvcCBvZmZzZXQ9IjAuMDEiIHN0b3AtY29sb3I9IiMxOThiYjQiLz48c3RvcCBvZmZzZXQ9IjAuNDQiIHN0b3AtY29sb3I9IiMyN2IyZDciLz48c3RvcCBvZmZzZXQ9IjAuNzkiIHN0b3AtY29sb3I9IiMyZmNiZWQiLz48c3RvcCBvZmZzZXQ9IjEiIHN0b3AtY29sb3I9IiMzMmQ0ZjUiLz48L2xpbmVhckdyYWRpZW50PjwvZGVmcz48cGF0aCBkPSJNNS41OSwxMy4xM0g5LjkxdjQuMzJINS41OVpNMS4xNSwxNy40NUg0Ljg3VjEzLjEzSC41NXYzLjcyQS42LjYsMCwwLDAsMS4xNSwxNy40NVptLS42LTVINC44N1Y4LjA5SC41NVoiIGZpbGw9InVybCgjYikiLz48cGF0aCBkPSJNMTEuNS41NWE1Ljg5LDUuODksMCwwLDEsNS45NSw2LDUuODksNS44OSwwLDAsMS01Ljk1LDUuOTVINS41NVY2LjVBNS44OSw1Ljg5LDAsMCwxLDExLjUuNTVaIiBmaWxsLXJ1bGU9ImV2ZW5vZGQiIGZpbGw9InVybCgjYykiLz48cmVjdCB4PSI3LjU5IiB5PSI1LjY1IiB3aWR0aD0iMS4zNiIgaGVpZ2h0PSI0LjA4IiBmaWxsPSIjZmZmIi8+PHJlY3QgeD0iMTAuMzEiIHk9IjcuMDEiIHdpZHRoPSIxLjM2IiBoZWlnaHQ9IjIuNzIiIGZpbGw9IiNmZmYiLz48cmVjdCB4PSIxMy4wMyIgeT0iNC4yOSIgd2lkdGg9IjEuMzYiIGhlaWdodD0iNS40NCIgZmlsbD0iI2ZmZiIvPjwvc3ZnPg==", label: "Platform Observability<br/>(Log Analytics & Automation Accounts)", pos: "b", w: 48, h: 48, constraint: "on" }

    Locals --> Naming
    Locals --> Sub
    Locals --> Entra
    Naming --> Net
    Naming --> Sec
    Naming --> Ops
```

</details>

Every workspace creating Azure resources instantiates the official AVM utility module [`Azure/avm-utl-naming/azure`](https://registry.terraform.io/modules/Azure/avm-utl-naming/azure):

```hcl
module "naming" {
  source  = "Azure/avm-utl-naming/azure"
  version = "~> 0.3"

  suffix = [local.workload, local.environment, local.region_short, local.instance]
}
```

### Multi-Instance Resources (Resource Groups & Subnets)

When a subscription or VNet contains multiple resources of the same type (such as `network` and `workload` resource groups, or `app` and `data` subnets), instantiate `Azure/avm-utl-naming/azure` with `for_each`:

```hcl
module "naming_rg" {
  for_each = toset(["network", "workload"])

  source  = "Azure/avm-utl-naming/azure"
  version = "~> 0.3"

  suffix = [local.workload, each.key, local.environment, local.region_short, local.instance]
}
```

### Global Uniqueness

For resources with globally unique names (such as Storage Accounts and Key Vaults) or shared workspaces where collisions are possible, use `.name_unique` instead of `.name`.

## Scope-Specific Conventions

| Resource / Scope | Convention | Example |
| --- | --- | --- |
| **Resource Group** | `module.naming.names.resource_group.name` | `rg-alz-mgmt-prod-cae-001` |
| **Log Analytics Workspace** | `module.naming.names.log_analytics_workspace.name` | `log-alz-mgmt-prod-cae-001` *(CAF uses `log`, not `law`)* |
| **Automation Account** | `module.naming.names.automation_account.name` | `aa-alz-mgmt-prod-cae-001` |
| **Virtual Network** | `module.naming.names.virtual_network.name` | `vnet-corp-app-prod-cae-001` |
| **Subnet** | `module.naming_subnets["<role>"].names.subnet.name` | `snet-app-prod-cae-001` |
| **VNet Peering** | `peer-<local-vnet>-to-<remote>` | `peer-vnet-corp-app-prod-cae-001-to-hub` |
| **Subscription** | `sub-<workload>-<environment>-<instance>` | `sub-corp-app-prod-001` |
| **Entra ID Security Group** | `grp-<org>-<persona>-<environment>` | `grp-acme-platform-admins-prod` |
| **Management Group** | ALZ standard hierarchy IDs | `platform`, `management`, `connectivity`, `identity`, `landing-zones`, `corp`, `online`, `sandbox`, `decommissioned` |

## ACME Corp End-to-End Naming Example

For an organization **ACME Corp** (`acme`) deploying in `canadaeast` (`cae`) with `instance = "001"`:

- **Entra ID & Tenant RBAC (`entra-rbac/`)**: `grp-acme-platform-admins-prod`, `grp-acme-network-admins-prod`, `grp-acme-security-readers-prod`, `grp-acme-corp-contributors-prod`
- **Platform Management (`management`)**: `sub-acme-mgmt-prod-001`, `rg-acme-mgmt-prod-cae-001`, `log-acme-mgmt-prod-cae-001`, `aa-acme-mgmt-prod-cae-001`
- **Platform Connectivity (`connectivity`)**: `sub-acme-conn-prod-001`, `rg-acme-conn-prod-cae-001`, `vnet-acme-conn-prod-cae-001`
- **Platform Identity (`identity`)**: `sub-acme-identity-prod-001`, `rg-acme-identity-network-prod-cae-001`, `vnet-acme-identity-prod-cae-001`, `snet-adds-prod-cae-001`, `peer-vnet-acme-identity-prod-cae-001-to-hub`
- **Corp Landing Zone (`corp` — ACME ERP)**: `sub-acme-erp-prod-001`, `rg-acme-erp-network-prod-cae-001`, `rg-acme-erp-workload-prod-cae-001`, `vnet-acme-erp-prod-cae-001`, `snet-app-prod-cae-001`, `stacmeerpprodcae001`
- **Online Landing Zone (`online` — ACME Storefront)**: `sub-acme-shop-prod-001`, `rg-acme-shop-network-prod-cae-001`, `vnet-acme-shop-prod-cae-001`, `snet-web-prod-cae-001`, `stacmeshopprodcae001`
- **Sandbox (`sandbox` — ACME ML R&D)**: `sub-acme-ml-sbx-001`, `rg-acme-ml-sbx-cae-001`, `vnet-acme-ml-sbx-cae-001`, `snet-default-sbx-cae-001`

See [management-groups.md](management-groups.md) for what Azure resources each management group holds, and [.agents/skills/azure-resource-naming/references/abbreviations.md](../.agents/skills/azure-resource-naming/references/abbreviations.md) for the full abbreviations reference table.
