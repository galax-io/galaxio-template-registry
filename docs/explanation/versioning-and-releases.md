# About versioning and releases

Why does `galaxio-registry.yaml` carry a `version` field that changes on pull requests, while tagged releases and `CHANGELOG.md` are published from `main` without separate release branches?

## Live trunk vs. tagged releases

Unlike a library or CLI binary whose users install a specific tagged release, `galaxio-cli` reads `galaxio-registry.yaml` directly from the `main` branch by default. There is no release branch sitting between a merged pull request and CLI users: the moment a change to `galaxio-registry.yaml` lands on `main`, it becomes the live default index.

Because `main` is live, the repository still needs two distinct mechanisms:

1. **Per-change manifest versioning**: Every pull request that modifies `galaxio-registry.yaml` must update the manifest's `version` field. This gives consumers and operators a monotonic version number inside the file itself to distinguish registry states on `main`.
2. **Immutable repository releases**: When maintainers cut a release through the release workflow, the workflow updates `version` in `galaxio-registry.yaml` and `CHANGELOG.md` from Conventional Commits on `main`, tags `vX.Y.Z`, and publishes the GitHub Release as a snapshot milestone of the registry. Once published, a tag is never moved, deleted, or reused, preserving an auditable history of registry states.

## Why PRs couple commit prefixes to bump levels

In many repositories, version numbers are touched only at release time. Here, pull requests that change `galaxio-registry.yaml` must bump its `version` field in the same change, matching the Conventional Commit prefix:

- A `feat` change must advance the minor version, reflecting an additive change such as registering a new template pack.
- A `fix` change must advance the patch version, reflecting a correction to an existing entry without expanding the catalog.

Linking the commit prefix to the manifest bump serves two purposes. First, it requires contributors to state whether a manifest change is additive or corrective at review time. Second, automated changelog generation uses those same Conventional Commit prefixes to group entries into `Features`, `Fixes`, and `Maintenance` in `CHANGELOG.md` when a release is cut.

## Why separate release branches are not used

Because `galaxio-cli` fetches `galaxio-registry.yaml` from `main` rather than from a release tag, maintaining parallel release branches would create versions that default CLI users never read. Keeping a single linear history on `main` and publishing immutable `vX.Y.Z` tags directly from `main` ensures that `galaxio-registry.yaml`, `CHANGELOG.md`, the Git tag, and the GitHub Release stay synchronized through one path.

## Related guides and reference

- [How to add or update a pack in the registry](../how-to/manage-packs.md) — bumping `galaxio-registry.yaml` in a pull request.
- [Manifests reference](../reference/manifests.md) — field rules for `galaxio-registry.yaml`.
- [CONTRIBUTING.md](../../CONTRIBUTING.md) — local validation checks and release workflow overview.
