# About versioning and releases

Why does `galaxio-registry.yaml` carry a `version` field that changes on pull requests, and what a tagged release adds to a manifest that is already live on `main`?

## Live trunk vs. tagged releases

Unlike a library or CLI binary whose users install a specific tagged release, `galaxio-cli` reads `galaxio-registry.yaml` directly from the `main` branch by default. There is no release branch sitting between a merged pull request and CLI users: the moment a change to `galaxio-registry.yaml` lands on `main`, it becomes the live default index.

Because `main` is live, the repository still needs two distinct mechanisms:

1. **Per-change manifest versioning**: Every pull request that modifies `galaxio-registry.yaml` must update the manifest's `version` field. This gives consumers and operators a monotonic version number inside the file itself to distinguish registry states on `main`.
2. **Immutable repository releases**: A maintainer releases the registry by pushing a `vX.Y.Z` tag. The release workflow accepts the tag only if it equals the manifest's `version` and sits on `main` or a `release/X.Y.0` branch, then publishes the GitHub Release with notes built from the Conventional Commits since the previous tag. The workflow changes no file and pushes no commit: `version` is moved by a pull request beforehand, and the notes live on GitHub Releases (`CHANGELOG.md` stops at 1.0.3). Once published, a tag is never moved, deleted, or reused, preserving an auditable history of registry states.

## Why PRs couple commit prefixes to bump levels

In many repositories, version numbers are touched only at release time. Here, pull requests that change `galaxio-registry.yaml` must bump its `version` field in the same change, matching the Conventional Commit prefix:

- A `feat` change must advance the minor version, reflecting an additive change such as registering a new template pack.
- A `fix` change must advance the patch version, reflecting a correction to an existing entry without expanding the catalog.

Linking the commit prefix to the manifest bump serves two purposes. First, it requires contributors to state whether a manifest change is additive or corrective at review time. Second, the release notes are grouped by those same Conventional Commit prefixes (`Features`, `Fixes`, `Documentation`, `Maintenance` and so on).

## Why release branches do not reach CLI users

Because `galaxio-cli` fetches `galaxio-registry.yaml` from `main` by default rather than from a release tag, a manifest that exists only on a release branch is one that default CLI users never read. A `release/X.Y.0` branch records a release line; changes meant for users go to `main`. The tag check against the manifest's `version` keeps `galaxio-registry.yaml`, the Git tag, and the GitHub Release in agreement.

## Related guides and reference

- [How to add or update a pack in the registry](../how-to/manage-packs.md) — bumping `galaxio-registry.yaml` in a pull request.
- [Manifests reference](../reference/manifests.md) — field rules for `galaxio-registry.yaml`.
- [CONTRIBUTING.md](../../CONTRIBUTING.md) — local validation checks and release workflow overview.
