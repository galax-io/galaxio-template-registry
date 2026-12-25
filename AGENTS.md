# galaxio-template-registry — Agent Guide

Default template registry for `galaxio-cli`: points the CLI to public template packs without containing the templates themselves.

## Role

Maintainer of the default template registry for `galaxio-cli`: a versioned manifest that points the CLI to public template packs. The principles of this repository are in `.specify/memory/constitution.md`.

## Stack

YAML manifest (`galaxio-registry.yaml`), bash scripts under `.github/scripts/` checked with shellcheck and actionlint, GitHub Actions (`ci`, `release`); release notes by git-cliff (`cliff.toml`). No build, no runtime.

## Commands

```bash
# hooks         scripts/install-hooks.sh once per clone (brew install lefthook shfmt shellcheck); the hook runs lefthook.yml, CI checks the same
# test          bash .github/scripts/check-registry-version-bump_test.sh
# release-check shellcheck .github/scripts/*.sh
# check         bash .github/scripts/check-registry-version-bump.sh      # needs the base ref, as in CI
# resolve       bash .github/scripts/check-registry-resolution.sh        # installs nothing; CI runs it with galaxio-cli
```

A change is done when the tests above pass and the jobs of `lefthook.yml`, the formatters and linters, find nothing; run them by hand where the hook does not run. The `# release-check` lines are what the release checks besides: run one when the change touches what it checks.

## Structure

`galaxio-registry.yaml` -> the manifest (packs and their sources, own semantic `version`); `.github/scripts/` -> version-bump checker with its test, resolution check; `.github/workflows/ci.yml` -> lint, versioning, integration resolution check; `.github/workflows/release.yml` -> manual release; `CHANGELOG.md`, `cliff.toml` -> release notes.

## Architecture

The manifest maps a pack name to a GitHub repository (`source: github:owner/repo`); the CLI then reads `galaxio-pack.yaml` from that repository and resolves a pack version to the release tagged `v<version>`. A change to the manifest must bump its `version` itself (minor for `feat`, patch for `fix`); the release workflow bumps it again on release. See `README.md` for the resolution chain.

## Test Model

The test rules are the constitution's Principle VIII; this is how each layer runs. A manifest change is checked by the resolution job, not by reading it.

| Layer | What it covers | Run |
|---|---|---|
| unit | the version-bump rule, with fixtures | `bash .github/scripts/check-registry-version-bump_test.sh` |
| integration | every pack of the manifest resolved end to end with a real `galaxio-cli` and GitHub; needs `yq`, `curl` and network | `bash .github/scripts/check-registry-resolution.sh` |
| shell | the git hook and the kit and rules checks | `bash <suite>_test.sh` under `.githooks/`, `scripts/` |

## Boundaries

**Always:** preserve backward compat for published public APIs and any downstream consumers. `galaxio-registry.yaml` = dependency truth, `.github/workflows/` = CI/release truth. Keep the manifest, its version bump and the resolution check in step.

**Ask first**, when the task or its spec does not already say so: a new or upgraded dependency, a breaking change of a published API or a serialized format, a change of how a release is built or published, a licence change. Others depend on these, and a published version cannot be taken back. With no one to answer, leave that part undone and say so in the answer.

**Never:** write explanatory comments inside function, method, or test bodies (comments are strictly for package/declaration documentation and mandatory tool directives); when changing code that holds such a comment, remove it and rework the code it excuses.

## Release

The maintainer releases from `galax-io/galaxio-sdlc-backlog` (BCKLG-1297): `scripts/release.sh galaxio-template-registry [vX.Y.Z]` checks that CI is green on `main`
and pushes the tag `vX.Y.Z`. The tag starts `release.yml`: it refuses a tag that is not on `main` or a `release/X.Y.0` branch or that
is not the `version` of `galaxio-registry.yaml`, and makes the GitHub Release with git-cliff's notes. The version is moved in a pull
request first, which CI checks; the workflow no longer bumps it, writes `CHANGELOG.md` or pushes to `main`. A publication that did not
finish is started again by hand: `release.yml` with the existing tag.

Do not tag by hand, and do not create `release/*` branches by hand (`release.sh` cuts them): the registry is consumed from `main` by `galaxio-cli`. Never delete a release tag and never reuse a version number: packs and the CLI resolve against them.
