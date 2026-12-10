# How to add or update a pack in the registry

Add a new pack entry or modify an existing one in `galaxio-registry.yaml` while satisfying all repository contracts and CI gates.

## Prerequisites

- The pack repository is accessible on GitHub and contains a valid `galaxio-pack.yaml` on its target branch (default `main`), with a declared `version` and matching `v<version>` tag.
- A backlog feature issue exists in `galax-io/galaxio-sdlc-backlog` for the change.

## 1. Validate the pack source before editing

Run `galaxio template validate` against the pack source you intend to add or update:

```sh
galaxio template validate github:<owner>/<repo>
```

If the pack uses a non-default branch, append `#<ref>` to the source.

## 2. Update `galaxio-registry.yaml` and its version

Edit `galaxio-registry.yaml` on a branch created from `main`:

- Under `packs`, add or update the entry with `name` (lowercase alphanumeric and hyphens), `source`, and `description`.
- Bump the top-level `version` field in `galaxio-registry.yaml` to match your commit prefix:
  - Adding a pack or feature (`feat:` / `feat(...):` commit): increment the **minor** version (for example, `1.0.3` -> `1.1.0`).
  - Fixing an existing entry (`fix:` / `fix(...):` commit): increment the **patch** version (for example, `1.0.3` -> `1.0.4`).

## 3. Update catalog metadata and `README.md` (when adding or removing a pack)

When adding or removing a pack, update two companion files in the same change:

1. In [`catalog-info.yaml`](../../catalog-info.yaml), add or remove the `galaxio.io/uses.<repo>` annotation under `metadata.annotations` and the `component:default/<repo>` entry under `spec.dependsOn`.
2. In [`README.md`](../../README.md), update the `Packs` table to match `galaxio-registry.yaml`.

## 4. Verify locally before opening a pull request

Run the local checks that mirror CI:

```sh
# Validate YAML syntax
find . -not -path './.git/*' \( -name '*.yaml' -o -name '*.yml' \) \
  -exec python3 -c "import sys, yaml; yaml.safe_load(open(sys.argv[1]))" {} \;

# Run the version-bump unit suite and check against main
bash .github/scripts/check-registry-version-bump_test.sh
SKIP_FETCH=1 BASE=main bash .github/scripts/check-registry-version-bump.sh

# Verify Spec Kit files were not altered
bash scripts/check-speckit.sh
```

If `yq` and `galaxio` are installed, run the full resolution check as well:

```sh
bash .github/scripts/check-registry-resolution.sh
```

If you also edited any `.sh` files, install hooks once (`bash scripts/install-hooks.sh`) or run `shellcheck .github/scripts/*.sh` and `shfmt -i 2 -ci -d`.

## 5. Commit and open the pull request

Use a Conventional Commit subject whose prefix (`feat` or `fix`) matches your `version` bump in `galaxio-registry.yaml`, and include the backlog linkage lines in the commit/PR body:

```text
feat(<pack>): add <pack> pack

Refs: BCKLG-<N>
```

In the PR description, include `Part of galax-io/galaxio-sdlc-backlog#<N>` and `Refs: BCKLG-<N>`, then wait for the `lint`, `versioning`, `integration resolution check`, `format`, and `speckit` checks to pass.

## See also

- [Manifests reference](../reference/manifests.md) — exact field rules for `galaxio-registry.yaml` and `catalog-info.yaml`.
- [CI, scripts, hooks, and release reference](../reference/ci-and-release.md) — details on each CI job and script.
- [Versioning and release model](../explanation/versioning-and-releases.md) — why PRs bump `galaxio-registry.yaml` before the release workflow runs.
