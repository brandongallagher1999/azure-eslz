# Architecture Diagrams (`docs/diagrams`)

Contains self-contained Mermaid diagram sources (`.mmd`) and pre-rendered strict-XML vector graphics (`.svg`) using the official [Microsoft Azure Architecture Icons](https://learn.microsoft.com/en-us/azure/architecture/icons/) and Terraform icons from [Icônes (`icones.js.org`)](https://icones.js.org/).

Each `.mmd` source embeds minified icon SVGs via `@{ img: "data:image/svg+xml;base64,...", pos: "b", w: 48, h: 48, constraint: "on" }` (kept under Mermaid's 50,000-character limit) so Mermaid blocks render natively in VS Code and Mermaid v11.3+, while the pre-rendered `.svg` files ensure consistent rendering in GitHub Markdown and standalone viewers.

| Diagram | Purpose | Embedded In |
| --- | --- | --- |
| [eslz-management-groups.mmd](eslz-management-groups.mmd) / [eslz-management-groups.svg](eslz-management-groups.svg) | Root MG hierarchy, platform/landing-zone workspaces, `lib/`, and `entra-rbac/` | [README.md](../../README.md) |
| [acme-platform-governance.mmd](acme-platform-governance.mmd) / [acme-platform-governance.svg](acme-platform-governance.svg) | ACME Corp Entra ID, Tenant Root, Platform Management, Hub Connectivity, and Identity Spoke | [docs/management-groups.md](../management-groups.md) |
| [acme-landing-zones.mmd](acme-landing-zones.mmd) / [acme-landing-zones.svg](acme-landing-zones.svg) | ACME Corp Hub-to-Corp peering, Online Edge, ML Sandbox, and Decommissioned scopes | [docs/management-groups.md](../management-groups.md) |
| [caf-naming-flow.mmd](caf-naming-flow.mmd) / [caf-naming-flow.svg](caf-naming-flow.svg) | Workspace settings and `Azure/avm-utl-naming/azure` CAF composition flow | [docs/naming-convention.md](../naming-convention.md) |
