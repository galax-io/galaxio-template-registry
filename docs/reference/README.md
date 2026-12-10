# Reference

Neutral technical descriptions of the manifests, pack catalog, CLI interface, and CI/release automation in `galaxio-template-registry`.

## Manifests and catalog

Schemas, field constraints, and the registered pack entries served from `main`.

- [Manifests reference](manifests.md) — schemas and field rules for `galaxio-registry.yaml`, `galaxio-pack.yaml`, and `catalog-info.yaml`.
- [Pack catalog reference](packs.md) — registered packs in `galaxio-registry.yaml` and the upstream templates in `galax-io/templates-gatling`.

## CLI and automation

Command interfaces, environment variables, GitHub Actions workflows, validation scripts, and Git hooks.

- [CLI commands and resolution reference](cli-commands.md) — `galaxio template` subcommands, registry precedence, archive fetching, and cache paths.
- [CI, scripts, hooks, and release reference](ci-and-release.md) — `ci.yml`, `format.yml`, `speckit.yml`, `release.yml`, validation scripts, `cliff.toml`, and `.githooks/`.

---

Looking for step-by-step procedures? See the [How-to guides](../how-to/README.md).
