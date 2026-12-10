# About versioning and releases

Why does `galaxio-registry.yaml` require a manual version bump on pull requests, only for the release workflow to overwrite that field again when creating a tag—and why are `release/*` branches forbidden here?

## Live trunk vs. tagged releases

Unlike a library or CLI binary whose users install a specific tagged release, `galaxio-cli` reads `galaxio-registry.yaml` directly from the `main` branch by default. There is no release branch sitting between a merged pull request and CLI users: the moment a change to `galaxio-registry.yaml` lands on `main`, it becomes the live default index.

Because `main` is live, the repository still needs two distinct mechanisms:

1. **Per-change manifest versioning**: Every pull request that modifies `galaxio-registry.yaml` must update the manifest's `version` field. This gives consumers and operators a monotonic version number inside the file itself to distinguish registry states on `main`.
2. **Immutable repository releases**: The manual `release` workflow creates a Git tag (`vX.Y.Z`), updates `CHANGELOG.md` from Conventional Commits, and publishes a GitHub Release. Once published, a tag is never moved, deleted, or reused, preserving an auditable history of registry states.

## Why PRs couple commit prefixes to bump levels

In many repositories, version numbers are touched only at release time. Here, `.github/scripts/check-registry-version-bump.sh` enforces a bump inside the pull request itself whenever `galaxio-registry.yaml` changes, and checks that the bump level matches the Conventional Commit prefix on the latest commit:

- A `feat` change must advance the minor version, reflecting an additive change such as registering a new template pack.
- A `fix` change must advance the patch version, reflecting a correction to an existing entry without expanding the catalog.

Linking the commit prefix to the manifest bump serves two purposes. First, it forces contributors to state whether a manifest change is additive or corrective at review time. Second, `cliff.toml` uses those same Conventional Commit prefixes to group entries into `Features`, `Fixes`, and `Maintenance` in `CHANGELOG.md` when a release is cut.

This check does have a known boundary: it inspects the latest commit subject (`git log -1 --pretty=%s`) rather than every commit in a multi-commit branch, and it relies on contributors keeping one semantic intent per PR.

## Why `release/*` branches are not used

Other repositories in the Galaxio organization cut `release/X.Y.0` branches for coordinated multi-repo releases and cherry-pick patches onto them. `galaxio-template-registry` explicitly forbids `release/*` branches and hand-crafted tags.

Because `galaxio-cli` fetches `galaxio-registry.yaml` from `main` rather than from a release tag, maintaining parallel `release/*` branches would create versions that default CLI users never read. Keeping a single linear history on `main` and publishing tags exclusively through `.github/workflows/release.yml` ensures that `galaxio-registry.yaml`, `CHANGELOG.md`, the Git tag, and the GitHub Release stay synchronized through one automated path.

## Related guides and reference

- [How to release a new version of the registry](../how-to/release-registry.md) — running the release workflow.
- [How to add or update a pack in the registry](../how-to/manage-packs.md) — bumping `galaxio-registry.yaml` in a pull request.
- [CI, scripts, hooks, and release reference](../reference/ci-and-release.md) — exact rules checked by CI and `cliff.toml`.
