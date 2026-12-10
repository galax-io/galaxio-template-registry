# About the architecture and resolution chain

Why does `galaxio-template-registry` store only pointers to pack repositories instead of hosting templates itself, and why does template resolution split discovery on `main` from archive downloads on release tags?

## Why pointers instead of a monorepo of templates

At first glance, storing every template directory directly inside `galaxio-template-registry` looks simpler: a single repository, a single pull request to change anything, and one archive for `galaxio-cli` to download. The registry avoids that model deliberately.

Templates belong to independent ecosystems—such as Gatling performance testing suites in `galax-io/templates-gatling`—that evolve on their own release cadence, carry their own build tools and tests, and accept contributions from pack maintainers. Copying template files or even duplicating `galaxio-pack.yaml` metadata into `galaxio-template-registry` would create a second source of truth that drifts whenever a pack repository ships a fix or adds a template. Keeping `galaxio-registry.yaml` as a pure index means each pack repository remains the sole owner of its templates and versions, while the registry provides a stable, single-file entry point for `galaxio-cli`.

The trade-off is that registry correctness depends on external repositories remaining reachable and valid. A pack repository that deletes a tag or breaks its `galaxio-pack.yaml` silently breaks CLI users even if `galaxio-template-registry` itself has not changed. The `integration resolution check` job in CI exists specifically to close that gap by exercising both GitHub metadata checks and `galaxio template list` against the live pack repositories.

## System context

The diagram below shows how `galaxio-template-registry` sits between maintainers, CLI users, `galaxio-cli`, pack repositories, and GitHub Actions.

```mermaid
C4Context
  title System Context — galaxio-template-registry
  Person(user, "CLI User", "Discovers and initializes project templates via galaxio-cli")
  Person(maintainer, "Registry Maintainer", "Registers packs and triggers registry releases")
  System(registry, "galaxio-template-registry", "Default template pack index (galaxio-registry.yaml) and CI/release automation")
  System_Ext(cli, "galaxio-cli", "Resolves registries, validates packs, and renders templates")
  System_Ext(packrepo, "Pack Repository", "Hosts galaxio-pack.yaml, template skeletons, and vX.Y.Z release tags (e.g., templates-gatling)")
  System_Ext(ci, "GitHub Actions", "Runs lint, version-bump, live resolution, formatting, and release workflows")

  Rel(user, cli, "Runs template commands")
  Rel(cli, registry, "Reads galaxio-registry.yaml from main", "HTTPS")
  Rel(cli, packrepo, "Reads galaxio-pack.yaml from main and downloads tag archives", "HTTPS")
  Rel(maintainer, registry, "Updates pack entries and runs release workflow")
  Rel(ci, registry, "Validates manifests and publishes releases")
  Rel(ci, packrepo, "Verifies galaxio-pack.yaml and release tags", "HTTPS")
```

## Why discovery reads `main` while rendering downloads tags

Resolution across the registry, pack manifest, and GitHub tags forms a three-level chain:

```text
galaxio-registry.yaml (main)
  └── pack source (github:owner/repo)
        └── galaxio-pack.yaml (main)
              └── pack version (X.Y.Z)
                    └── GitHub tag archive (vX.Y.Z)
```

Notice the deliberate asymmetry between the first two hops and the third:

- **Discovery is dynamic (`main`)**: `galaxio-cli` reads `galaxio-registry.yaml` from `main` by default, and then reads each pack's `galaxio-pack.yaml` from the pack repository's `main` branch (unless the pack's `source` specifies `#<ref>`). Reading `main` lets users see newly released pack versions immediately via `galaxio template list` without waiting for a coordinated pull request in the registry repository.
- **Rendering is pinned (tag `v<version>`)**: When a user runs `galaxio template init`, `galaxio-cli` does not render template files from `main`. Instead, it appends `#v<packVersion>` to a GitHub pack source and downloads the ZIP archive for that immutable Git tag. This shields users from half-finished commits or un-released edits on a pack repository's `main` branch, while allowing pack maintainers to promote a new version simply by tagging a release and bumping `version` in `galaxio-pack.yaml`.

This design also explains why the registry supports `local:` overrides in `galaxio-cli`. Because `galaxio-registry.yaml` is always live for default users once merged to `main`, contributors and pack authors need a way to test registry or pack changes locally before merging. For the exact commands and manifest schemas, see the [CLI commands reference](../reference/cli-commands.md) and [Manifests reference](../reference/manifests.md).

## Related guides

- [How to pin, inspect, and update pack versions](../how-to/manage-pack-versions.md) — managing pack versions in practice.
- [About versioning and releases](versioning-and-releases.md) — why the registry itself carries a version and uses a single release workflow without `release/*` branches.
