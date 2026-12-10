# How to release a new version of the registry

Publish a tagged release and GitHub Release of `galaxio-template-registry` using the automated release workflow. Never create release tags, `release/*` branches, or `CHANGELOG.md` entries by hand.

## Prerequisites

- All intended pull requests are merged into `main` and CI is green on `main`.
- You have permission to trigger `workflow_dispatch` on `galax-io/galaxio-template-registry`.
- You have chosen an unused semantic version `X.Y.Z` (without a `v` prefix).

## Trigger the release workflow

1. Open the **Actions** tab of `galax-io/galaxio-template-registry` on GitHub and select the **release** workflow (or use `gh workflow run`).
2. Run the workflow on `main` with the `version` input set to `X.Y.Z` (for example `1.1.0`):

   ```sh
   gh workflow run release.yml --repo galax-io/galaxio-template-registry --ref main -f version=1.1.0
   ```

The workflow will refuse to run if `version` does not match `^[0-9]+\.[0-9]+\.[0-9]+$`, if tag `v<version>` already exists, or if setting `version` and regenerating `CHANGELOG.md` produces no git diff.

## Verify the published release

Once the workflow completes:

1. Pull `main` and check that the bot commit `chore(release): bump version to v<version>` updated `galaxio-registry.yaml` and `CHANGELOG.md`.
2. Confirm tag `v<version>` and its GitHub Release appear with the notes generated from `cliff.toml`.

## See also

- [CI, scripts, hooks, and release reference](../reference/ci-and-release.md) — exact steps executed by `.github/workflows/release.yml` and grouping rules in `cliff.toml`.
- [Versioning and release model](../explanation/versioning-and-releases.md) — why tags are immutable and how `galaxio-cli` consumes `main` vs. tags.
