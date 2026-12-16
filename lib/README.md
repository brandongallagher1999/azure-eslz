# Custom ALZ Library (`lib/`)

This directory holds optional organization-specific extensions to Microsoft's upstream [Azure Landing Zones Library](https://github.com/Azure/Azure-Landing-Zones-Library) consumed by the `alz` Terraform provider.

## Folder Layout

- `archetypes/` — Custom archetype definition or override files (`*.alz_archetype_definition.json` or `.yaml`, `*.alz_archetype_override.json` or `.yaml`).
- `policy_definitions/` — Custom Azure Policy definitions (`*.alz_policy_definition.json`).

## Enabling Local Library Overrides

In `tenant-root/providers.tf`, set `enable_custom_library = true` in `tenant-root/locals.tf` (or add a `custom_url` entry alongside the upstream `platform/alz` reference):

```hcl
provider "alz" {
  library_references = [
    {
      path = "platform/alz"
      ref  = var.alz_library_ref
    },
    {
      custom_url = "${path.root}/../lib"
    }
  ]
}
```
