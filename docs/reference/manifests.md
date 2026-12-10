# Manifests Reference

Specifications for the YAML manifests stored in or resolved from `galaxio-template-registry`.

## Registry manifest (`galaxio-registry.yaml`)

Located at the repository root (`galaxio-registry.yaml`).

### Top-level fields

| Field | Type | Required | Description |
| --- | --- | --- | --- |
| `apiVersion` | string | Yes | Must be `galaxio.io/v1`. |
| `kind` | string | Yes | Must be `TemplateRegistry`. |
| `version` | string | Yes (in this repository) | Semantic version (`X.Y.Z`) of the registry manifest. Enforced by [`.github/scripts/check-registry-version-bump.sh`](../../.github/scripts/check-registry-version-bump.sh) and updated by [`.github/workflows/release.yml`](../../.github/workflows/release.yml). Optional (`omitempty`) in `galaxio-cli`'s `Registry` parser. |
| `packs` | array | Yes | Non-empty list of pack entries (`minItems: 1`). |

### `packs[]` entry fields

| Field | Type | Required | Constraints / Default | Description |
| --- | --- | --- | --- | --- |
| `name` | string | Yes | Pattern `^[a-z][a-z0-9-]*$` in `galaxio-cli` schema; non-empty string in `ValidateRegistry`. | Pack identifier used in template references (`<pack>/<template>`). |
| `source` | string | Yes | Non-empty string. | Location of the pack repository or directory. |
| `description` | string | No | — | Human-readable summary of the pack. |

### Supported `source` formats

`galaxio-cli` (`SourceFetcher.readManifest` and `SourceFetcher.materializeSource`) and [`.github/scripts/check-registry-resolution.sh`](../../.github/scripts/check-registry-resolution.sh) parse these source forms:

| Prefix | Format | Resolution target |
| --- | --- | --- |
| `github:` | `github:<owner>/<repo>[/<subpath>][#<ref>]` | Fetches manifests from `raw.githubusercontent.com/<owner>/<repo>/<ref>/<subpath>`. Default `<ref>` is `main`. Archives for `github:` sources download from `codeload.github.com`. `check-registry-resolution.sh` only checks `github:` sources remotely and skips other prefixes. |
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

> **Note on JSON Schema:** `galaxio-cli` includes `schemas/galaxio-registry.schema.json` with `additionalProperties: false` and does not list the top-level `version` property, whereas this repository requires `version` on `galaxio-registry.yaml` (Constitution Principles II and IV, enforced by `check-registry-version-bump.sh`).

## Pack manifest (`galaxio-pack.yaml`)

`galaxio-pack.yaml` lives in each pack repository, not in `galaxio-template-registry`. Both `galaxio-cli` (`ValidatePack`) and [`.github/scripts/check-registry-resolution.sh`](../../.github/scripts/check-registry-resolution.sh) validate its structure during resolution.

### Top-level fields

| Field | Type | Required | Description |
| --- | --- | --- | --- |
| `apiVersion` | string | Yes | Must be `galaxio.io/v1`. |
| `kind` | string | Yes | Must be `TemplatePack`. |
| `name` | string | Yes | Non-empty pack name; becomes the `<pack>` prefix in `<pack>/<template>`. |
| `version` | string | Yes (`galaxio-cli`); optional (resolution script) | Semantic version of the pack (for example `0.16.6`). `galaxio-cli` `ValidatePack` rejects an empty `version`. When non-empty, `check-registry-resolution.sh` requires a matching GitHub release tag or Git tag `v<version>`, and `galaxio template init` downloads tag `v<version>`. |
| `description` | string | No | Human-readable summary of the pack. |
| `templates` | array | Yes | List of templates in the pack. `check-registry-resolution.sh` requires at least one entry. |

### `templates[]` entry fields

| Field | Type | Required | Description |
| --- | --- | --- | --- |
| `name` | string | Yes | Non-empty template name; forms `<pack>/<template>`. |
| `version` | string | No | Individual template version. Displayed by `galaxio template list` (falls back to pack `version` if empty, or `coming soon` when `path` is empty). |
| `path` | string | No | Relative path to the template directory containing `galaxio-template.yaml`. Must not contain `..`. Empty `path` marks the template as a placeholder (`coming soon`). |
| `description` | string | No | Human-readable summary of the template. |

## Catalog metadata (`catalog-info.yaml`)

Located at the repository root (`catalog-info.yaml`), declaring Backstage component metadata and dependencies:

| Field | Value / Type | Description |
| --- | --- | --- |
| `apiVersion` | `backstage.io/v1alpha1` | Backstage catalog schema version. |
| `kind` | `Component` | Entity kind. |
| `metadata.name` | `galaxio-template-registry` | Component name. |
| `metadata.annotations["github.com/project-slug"]` | `galax-io/galaxio-template-registry` | GitHub repository slug. |
| `metadata.annotations["galaxio.io/uses.<repo>"]` | string | Typed dependency annotation for each pack repository and template repository (currently `galaxio.io/uses.templates-gatling` and `galaxio.io/uses.spec-kit-galaxio-bootstrap`). |
| `spec.type` | `library` | Component type. |
| `spec.lifecycle` | `production` | Lifecycle stage. |
| `spec.owner` | `galaxio` | Owning team. |
| `spec.dependsOn` | array of entity refs | Lists `component:default/templates-gatling` and `component:default/spec-kit-galaxio-bootstrap`. |

## See also

- [Packs reference](packs.md) — packs currently registered in `galaxio-registry.yaml`.
- [How to add or update a pack](../how-to/manage-packs.md) — step-by-step instructions for modifying `galaxio-registry.yaml` and `catalog-info.yaml`.
- [Architecture and resolution chain](../explanation/architecture-and-resolution.md) — why registry pointers and pack versions are separated across repositories.
