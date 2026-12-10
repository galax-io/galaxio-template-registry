# Manifests Reference

Specifications for the YAML manifests stored in or resolved from `galaxio-template-registry`.

## Registry manifest (`galaxio-registry.yaml`)

Located at the repository root (`galaxio-registry.yaml`).

### Top-level fields

| Field | Type | Required | Description |
| --- | --- | --- | --- |
| `apiVersion` | string | Yes | Must be `galaxio.io/v1`. |
| `kind` | string | Yes | Must be `TemplateRegistry`. |
| `version` | string | Yes (in `galaxio-template-registry`) | Semantic version (`X.Y.Z`) of the registry manifest. Required in `galaxio-template-registry`; optional in custom registries read by `galaxio-cli`. |
| `packs` | array | Yes | Non-empty list of pack entries (`minItems: 1`). |

### `packs[]` entry fields

| Field | Type | Required | Constraints / Default | Description |
| --- | --- | --- | --- | --- |
| `name` | string | Yes | Pattern `^[a-z][a-z0-9-]*$` in `galaxio-cli` schema; must be a non-empty string. | Pack identifier used in template references (`<pack>/<template>`). |
| `source` | string | Yes | Non-empty string. | Location of the pack repository or directory. |
| `description` | string | No | — | Human-readable summary of the pack. |

### Supported `source` formats

`galaxio-cli` supports these registry and pack source forms:

| Prefix | Format | Resolution target |
| --- | --- | --- |
| `github:` | `github:<owner>/<repo>[/<subpath>][#<ref>]` | Fetches manifests from `raw.githubusercontent.com/<owner>/<repo>/<ref>/<subpath>`. Default `<ref>` is `main`. Archives for `github:` sources download from `codeload.github.com`. |
| `local:` | `local:<path>` | Reads manifests and template files from `<path>` on the local filesystem. |
| `http://` / `https://` | Direct URL | Reads manifests via HTTP GET. Rendering (`template init`) from direct HTTP/HTTPS URL sources is not supported. |

### Current manifest example

```yaml
apiVersion: galaxio.io/v1
kind: TemplateRegistry
version: 1.0.3
packs:
  - name: gatling
    source: github:galax-io/templates-gatling
    description: Gatling performance testing templates
```

> **Note on JSON Schema:** `galaxio-cli` includes `schemas/galaxio-registry.schema.json` with `additionalProperties: false` and does not list the top-level `version` property, whereas `galaxio-template-registry` requires `version` on `galaxio-registry.yaml`.

## Pack manifest (`galaxio-pack.yaml`)

`galaxio-pack.yaml` lives in each pack repository, not in `galaxio-template-registry`. `galaxio-cli` validates its structure during pack resolution.

### Top-level fields

| Field | Type | Required | Description |
| --- | --- | --- | --- |
| `apiVersion` | string | Yes | Must be `galaxio.io/v1`. |
| `kind` | string | Yes | Must be `TemplatePack`. |
| `name` | string | Yes | Non-empty pack name; becomes the `<pack>` prefix in `<pack>/<template>`. |
| `version` | string | Yes | Semantic version of the pack (for example `0.16.6`). Must be non-empty and have a matching Git tag `v<version>` (or GitHub release) so `galaxio template init` can download the archive. |
| `description` | string | No | Human-readable summary of the pack. |
| `templates` | array | Yes | List of templates in the pack. |

### `templates[]` entry fields

| Field | Type | Required | Description |
| --- | --- | --- | --- |
| `name` | string | Yes | Non-empty template name; forms `<pack>/<template>`. |
| `version` | string | No | Individual template version. Displayed by `galaxio template list` (falls back to pack `version` if empty, or `coming soon` when `path` is empty). |
| `path` | string | No | Relative path to the template directory containing `galaxio-template.yaml`. Must not contain `..`. Empty `path` marks the template as a placeholder (`coming soon`). |
| `description` | string | No | Human-readable summary of the template. |

## See also

- [Packs reference](packs.md) — packs currently registered in `galaxio-registry.yaml`.
- [How to add or update a pack](../how-to/manage-packs.md) — step-by-step instructions for modifying `galaxio-registry.yaml`.
- [Architecture and resolution chain](../explanation/architecture-and-resolution.md) — why registry pointers and pack versions are separated across repositories.
