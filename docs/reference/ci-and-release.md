# CI, Scripts, Hooks, and Release Reference

Reference for automation workflows, validation scripts, Git hooks, and release mechanics in `galaxio-template-registry`.

## GitHub Actions workflows

### `ci` ([`.github/workflows/ci.yml`](../../.github/workflows/ci.yml))

- **Triggers**: `pull_request`, `push` to `main`, `workflow_dispatch`.
- **Permissions**: `contents: read`.
- **Concurrency**: `ci-${{ github.workflow }}-${{ github.event.pull_request.number || github.ref }}` (`cancel-in-progress: true`).
- **Jobs**:
  1. **`lint`** (Go `1.24.x`):
     - `shellcheck .github/scripts/*.sh`
     - `actionlint` (`v1.7.8`)
     - `yaml.safe_load` check on every `*.yaml` and `*.yml` file outside `./.git/`
  2. **`versioning`** (`fetch-depth: 0`):
     - `bash .github/scripts/check-registry-version-bump_test.sh`
     - `bash .github/scripts/check-registry-version-bump.sh` (runs only when `github.event_name == 'pull_request'`)
  3. **`integration`** (`integration resolution check`, Go `1.27.x`):
     - Installs `github.com/mikefarah/yq/v4@v4.54.1` and `github.com/galax-io/galaxio-cli/cmd/galaxio@latest`
     - Runs `bash .github/scripts/check-registry-resolution.sh` with `GITHUB_TOKEN=${{ github.token }}` and `GALAXIO_BIN=galaxio`

### `format` ([`.github/workflows/format.yml`](../../.github/workflows/format.yml))

- **Triggers**: `pull_request`, `push` to `main`, `workflow_dispatch`.
- **Permissions**: `contents: read`.
- **Job `format`**: Installs `mvdan.cc/sh/v3/cmd/shfmt@v3.14.1` (Go `1.26`) and runs `shfmt -i 2 -ci -d` on all tracked `*.sh` files excluding `.specify`, `.claude/skills`, and `.agents/skills`.

### `speckit` ([`.github/workflows/speckit.yml`](../../.github/workflows/speckit.yml))

- **Triggers**: `pull_request` (`opened`, `synchronize`, `reopened`, `ready_for_review`).
- **Permissions**: `contents: read`.
- **Job `speckit`**: Runs `bash scripts/check-speckit.sh`.

### `release` ([`.github/workflows/release.yml`](../../.github/workflows/release.yml))

- **Trigger**: `workflow_dispatch` with required input `version` (string, for example `1.1.0`).
- **Permissions**: `contents: write`.
- **Concurrency**: `release-publish` (`cancel-in-progress: false`).
- **Execution steps**:
  1. Validates `version` matches `^[0-9]+\.[0-9]+\.[0-9]+$`.
  2. Checks out `main` with `fetch-depth: 0` and verifies tag `v${VERSION}` does not exist.
  3. Rewrites the top-level `version:` line in `galaxio-registry.yaml` to `${VERSION}`.
  4. Runs `orhun/git-cliff-action` (`v4.9.1`, config `cliff.toml`) twice: once to update `CHANGELOG.md` (`--tag v${VERSION}`), once to generate `NOTES.md` (`--tag v${VERSION} --unreleased --strip header`).
  5. Stages `galaxio-registry.yaml` and `CHANGELOG.md`; fails if `git diff --cached --exit-code` reports no changes; commits `chore(release): bump version to v${VERSION}` as `github-actions[bot]`.
  6. Creates tag `v${VERSION}`, pushes `main` and `v${VERSION}`, and runs `gh release create "v${VERSION}" --title "v${VERSION}" --notes-file NOTES.md`.

## Validation and utility scripts

### `.github/scripts/check-registry-resolution.sh`

Verifies every pack in a registry manifest against GitHub and optionally via `galaxio template list`.

- **Signature**: `bash .github/scripts/check-registry-resolution.sh [registry_file]`
- **Parameters**:
  - `registry_file`: Path to registry manifest (default: `galaxio-registry.yaml`).
- **Dependencies**: `curl`, `yq`.
- **Environment variables**:
  - `GITHUB_TOKEN`: Optional bearer token for GitHub API requests (raises rate limit from 60 to 5000 req/h).
  - `GALAXIO_BIN`: Optional path to `galaxio` binary (defaults to `command -v galaxio`; if absent, skips the CLI check).
- **Checks performed**:
  1. Verifies `.packs | length` is greater than `0`.
  2. For each pack: skips remote checks if `source` does not start with `github:`; parses `github:<owner>/<repo>[#<ref>]` (default ref `main`).
  3. Checks `https://api.github.com/repos/<repo>` returns HTTP 2xx.
  4. Fetches `https://raw.githubusercontent.com/<repo>/<ref>/galaxio-pack.yaml` and requires `apiVersion == "galaxio.io/v1"`, `kind == "TemplatePack"`, non-empty `name`, and `.templates | length > 0`.
  5. If `.version` is non-empty, requires `https://api.github.com/repos/<repo>/releases/tags/v<version>` or `https://api.github.com/repos/<repo>/git/ref/tags/v<version>` to succeed.
  6. Checks `https://api.github.com/repos/<repo>/releases?per_page=1` for `"tag_name"` (logs `WARN` if absent).
  7. When `galaxio` binary is available, runs `<galaxio_bin> template list --registry local:<dir> --output json` and requires `"name"` in output.
- **Exit status**: `0` if `failures == 0`; `1` if `registry_file` is missing, `pack_count == 0`, or any pack/CLI check fails.

### `.github/scripts/check-registry-version-bump.sh`

Enforces semantic version bumps whenever `galaxio-registry.yaml` changes on a PR branch.

- **Signature**: `bash .github/scripts/check-registry-version-bump.sh`
- **Environment variables**:
  - `BASE_REF`: Base branch name (default: `${GITHUB_BASE_REF:-main}`).
  - `BASE`: Git ref to diff against (default: `origin/${base_ref}`).
  - `SKIP_FETCH`: Set to `1` to skip `git fetch origin "${base_ref}" --depth=1`.
- **Rules**:
  - Exits `0` immediately if `git diff --name-only "${base}"...HEAD -- galaxio-registry.yaml` is empty.
  - Fails (`exit 1`) if `galaxio-registry.yaml` lacks a top-level `version:` field or if `new_version == old_version`.
  - Inspects `git log -1 --pretty=%s`:
    - `feat:*` or `feat(*`: requires `new_major == old_major` and `new_minor > old_minor`.
    - `fix:*` or `fix(*`: requires `new_major == old_major`, `new_minor == old_minor`, and `new_patch > old_patch`.
- **Test suite**: `.github/scripts/check-registry-version-bump_test.sh` (7 hermetic test cases run with `SKIP_FETCH=1 BASE=main`).

### `scripts/check-speckit.sh`

Verifies that shared Spec Kit files (`.claude/skills/speckit-*`, `.agents/skills/speckit-*`, and `.specify/` excluding `.specify/memory/`, `.specify/feature.json`, and CLI runtime state) match `.specify/speckit-kit.sha256` (with optional `.specify/speckit-overlay.sha256`).

- **Signature**: `bash scripts/check-speckit.sh`
- **Exit status**: `0` on match; `1` on `MODIFIED`, `MISSING`, `EXTRA`, or `OVERLAY` mismatches; `2` if manifest or hash tool (`sha256sum`/`shasum`) is missing.
- **Test suite**: `scripts/check-speckit_test.sh`.

### `scripts/install-hooks.sh` and `.githooks/`

- **`scripts/install-hooks.sh`**: Sets `git config core.hooksPath .githooks` and marks `.githooks/*` executable.
- **`.githooks/pre-commit`**: Runs `lefthook run pre-commit --no-auto-install` using [`lefthook.yml`](../../lefthook.yml), which runs `shfmt -i 2 -ci -w` on staged `*.sh` files outside `.specify/**`, `.claude/skills/**`, and `.agents/skills/**`.
- **`.githooks/post-checkout`**: Copies untracked `AGENTS.md` / `CLAUDE.md` or warns when a new worktree's tracked copy is behind `origin/main`. Test suite: `.githooks/post-checkout_test.sh`.

## Changelog configuration (`cliff.toml`)

`cliff.toml` configures `git-cliff` with `conventional_commits = true`, `filter_unconventional = false`, `tag_pattern = "v[0-9]*"`, and groups commits into:

- `Breaking changes` (`!:` or `BREAKING CHANGE`)
- `Features` (`^feat`)
- `Fixes` (`^fix`)
- `Performance` (`^perf`)
- `Documentation` (`^docs`)
- `Dependencies` (`^chore\(deps\)`)
- `Maintenance` (`^(refactor|test|ci|build|chore|style|revert)`)
- `Other` (catch-all)

## See also

- [How to add or update a pack](../how-to/manage-packs.md) — applying these rules when submitting a PR.
- [How to release the registry](../how-to/release-registry.md) — running the manual release workflow.
- [Versioning and release model](../explanation/versioning-and-releases.md) — rationale behind the dual bump and release workflow design.
