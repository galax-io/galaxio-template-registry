# How to add or update a pack in the registry

Add a new pack entry or modify an existing one in `galaxio-registry.yaml` so `galaxio-cli` can discover and resolve the pack.

## Prerequisites

- The pack repository is accessible on GitHub and contains a valid `galaxio-pack.yaml` on its target branch (default `main`), with a declared `version` and matching `v<version>` tag.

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

## 3. Update `README.md` and `catalog-info.yaml` (when adding or removing a pack)

When adding or removing a pack in `galaxio-template-registry`, update both of the following in the same change as `galaxio-registry.yaml`:

- The `Packs` table in [`README.md`](../../README.md) to match `galaxio-registry.yaml`.
- `metadata.annotations["galaxio.io/uses.<repo>"]` and `spec.dependsOn` (`component:default/<repo>`) in [`catalog-info.yaml`](../../catalog-info.yaml) (see [`CONTRIBUTING.md`](../../CONTRIBUTING.md)).

## 4. Test locally with `galaxio-cli`

Verify that `galaxio-cli` resolves your updated local registry before opening a pull request:

```sh
galaxio template list --registry local:.
```

If you are contributing a pull request to `galax-io/galaxio-template-registry`, also run the repository checks documented in [`CONTRIBUTING.md`](../../CONTRIBUTING.md).

## 5. Commit and open the pull request

Use a Conventional Commit subject whose prefix (`feat` or `fix`) matches your `version` bump in `galaxio-registry.yaml`:

```text
feat(<pack>): add <pack> pack
```

Open the pull request and ensure all repository checks in [`CONTRIBUTING.md`](../../CONTRIBUTING.md) pass.

## See also

- [Manifests reference](../reference/manifests.md) — exact field rules for `galaxio-registry.yaml`.
- [Versioning and release model](../explanation/versioning-and-releases.md) — why PRs bump `galaxio-registry.yaml` before a release tag is cut.
