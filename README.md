# galaxio-template-registry

Default template registry for `galaxio-cli`.

The registry points `galaxio-cli` to public template pack repositories via [`galaxio-registry.yaml`](galaxio-registry.yaml); it does not store template files itself.

## Packs

| Name | Source | Description |
| --- | --- | --- |
| `gatling` | `github:galax-io/templates-gatling` | Gatling performance testing templates |

## Documentation

Full documentation lives under [`docs/`](docs/README.md), organized into four sections:

- **[Tutorials](docs/tutorials/README.md)**: Guided local walkthrough for adding a pack entry and running repository checks.
- **[How-to guides](docs/how-to/README.md)**: Task-focused instructions for overriding the default registry, pinning or updating pack versions, managing pack entries, and cutting registry releases.
- **[Reference](docs/reference/README.md)**: Specifications for `galaxio-registry.yaml`, `galaxio-pack.yaml`, `catalog-info.yaml`, registered packs, `galaxio template` CLI commands, and CI/release scripts.
- **[Explanation](docs/explanation/README.md)**: Design rationale for the pointer-only architecture, three-level resolution chain, and trunk-live versioning model.
