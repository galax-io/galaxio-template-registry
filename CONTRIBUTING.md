# Contributing to `galaxio-template-registry`

This guide covers contributor workflows, local validation checks, and CI gates for `galaxio-template-registry`.

## Adding or updating a pack

1. Create a branch from `main` and validate the target pack source:

   ```sh
   galaxio template validate github:<owner>/<repo>
   ```

2. Update `galaxio-registry.yaml` (`name`, `source`, `description`) and bump its top-level `version` to match the Conventional Commit prefix on your latest commit:
   - `feat:` / `feat(...):` — increment the **minor** version (for example, `1.0.3` -> `1.1.0`).
   - `fix:` / `fix(...):` — increment the **patch** version (for example, `1.0.3` -> `1.0.4`).
3. When adding or removing a pack, also update in the same PR:
   - the `Packs` table in [`README.md`](README.md)
   - `metadata.annotations["galaxio.io/uses.<repo>"]` and `spec.dependsOn` (`component:default/<repo>`) in `catalog-info.yaml`

## Local checks

Run these checks from a branch off `main` before opening a pull request:

```sh
# Validate YAML syntax
find . -not -path './.git/*' \( -name '*.yaml' -o -name '*.yml' \) \
  -exec python3 -c "import sys, yaml; yaml.safe_load(open(sys.argv[1]))" {} \;

# Run the version-bump unit suite and check against main
bash .github/scripts/check-registry-version-bump_test.sh
SKIP_FETCH=1 BASE=main bash .github/scripts/check-registry-version-bump.sh

# Run the shell suites of the scripts and hooks
rc=0; for t in scripts/*_test.sh .githooks/*_test.sh; do bash "$t" || rc=1; done; [ "$rc" = 0 ]

# Verify Spec Kit files match .specify/speckit-kit.sha256
bash scripts/check-speckit.sh
```

If `yq`, `curl`, and optionally `galaxio` are installed, run the live pack resolution check:

```sh
bash .github/scripts/check-registry-resolution.sh
```

If you edit any `*.sh` scripts, enable the repository Git hooks once (`bash scripts/install-hooks.sh` with `lefthook`, `shfmt` and `shellcheck`) and run `shellcheck .github/scripts/*.sh` and `shfmt -i 2 -ci -d` (the pre-commit hook runs `shfmt -w`, and `shellcheck` on `.github/scripts/`). Do not edit files under `.specify/` (except `.specify/memory/`), `.claude/skills/speckit-*`, or `.agents/skills/speckit-*` directly.

## CI checks and releases

Pull requests run three workflows:

- **`ci`** ([`.github/workflows/ci.yml`](.github/workflows/ci.yml)): `lint` (`shellcheck`, `actionlint`, YAML syntax), `versioning` (`check-registry-version-bump_test.sh` and `check-registry-version-bump.sh`), and `integration resolution check` (`check-registry-resolution.sh` with `galaxio`).
- **`format`** ([`.github/workflows/format.yml`](.github/workflows/format.yml)): `shfmt -i 2 -ci -d` on tracked `*.sh` files outside the shared Spec Kit directories.
- **`speckit`** ([`.github/workflows/speckit.yml`](.github/workflows/speckit.yml)): `scripts/check-speckit.sh`.

Maintainers publish a release by pushing the tag `v<version>` with `scripts/release.sh` of `galax-io/galaxio-sdlc-backlog`; it starts the **`release`** workflow ([`.github/workflows/release.yml`](.github/workflows/release.yml)), which checks that the tag is on `main` and is the `version` of `galaxio-registry.yaml`, and creates the GitHub Release with `git-cliff` notes (`cliff.toml`). Move `version` in a pull request first. Do not create release tags or `release/*` branches by hand.
