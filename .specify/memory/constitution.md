# galaxio-template-registry Constitution

## Core Principles

### I. Pointers, not templates

- The repository MUST NOT contain template content. `galaxio-registry.yaml` maps a pack
  name to the repository that holds the pack; templates live and are versioned in that
  repository (today `galax-io/templates-gatling`).
- `galaxio-registry.yaml` at the repository root MUST stay the single registry manifest.
  A second manifest, a per-pack copy of `galaxio-pack.yaml`, or a pack version pinned in
  the registry is a violation: pack versions are pinned in the pack's own
  `galaxio-pack.yaml` (`README.md`, "Pinning and inspecting versions").

Rationale: the registry is an index. Duplicating pack data here creates a second source
of truth that drifts from the pack repositories the CLI actually downloads from.

### II. The manifest is a public contract of galaxio-cli

- `galaxio-cli` reads this repository by default, from `main`. The shape of
  `galaxio-registry.yaml` — `apiVersion: galaxio.io/v1`, `kind: TemplateRegistry`, a
  top-level `version`, and `packs[]` entries with `name`, `source` and `description` —
  MUST NOT change without a change to `galaxio-cli` that reads the new shape, planned in
  the same feature.
- A `source` MUST use a form the CLI resolves: `github:owner/repo`, optionally
  `#ref` (default `main`), as parsed by `.github/scripts/check-registry-resolution.sh`.
- Removing or renaming an existing pack `name` is a breaking change for users who run
  `galaxio template` commands against it; it MUST be a deliberate, stated decision in
  the feature's spec, never a side effect.
- `main` MUST always hold a manifest the CLI can resolve: there is no release branch
  between a merge and the users.

Rationale: every merge to `main` reaches every CLI user that has not overridden
`--registry`. Compatibility is deliberate.

### III. Every listed pack resolves

- Every entry in `packs` MUST point to an accessible GitHub repository whose
  `galaxio-pack.yaml` on the referenced branch has `apiVersion: galaxio.io/v1`,
  `kind: TemplatePack`, a `name` and at least one template; a declared pack `version`
  MUST have a resolvable tag `v<version>`. These are the checks of
  `check-registry-resolution.sh`.
- The `integration resolution check` job in `.github/workflows/ci.yml` (real
  `galaxio-cli`, real GitHub) MUST stay part of CI and MUST NOT be replaced by
  stubs or fixtures. A manifest change is accepted on that job's result, not on reading.

Rationale: the registry's only value is that its entries work end to end; the real CLI
resolution path catches drift that a static check would miss.

### IV. The manifest carries its own version

- A pull request that changes `galaxio-registry.yaml` MUST change its top-level
  `version`: a minor bump when the change is a `feat`, a patch bump when it is a `fix`
  (`.github/scripts/check-registry-version-bump.sh`, run by the `versioning` job; its
  rule is what `check-registry-version-bump_test.sh` asserts).
- `version` MUST stay semantic `X.Y.Z` and MUST NOT go backwards.

Rationale: the version is how consumers tell registry states apart; the bump rule ties it
to the nature of the change.

### V. Releases come only from the release workflow

- A release MUST be made by `.github/workflows/release.yml` (`workflow_dispatch`, input
  `version`): it validates `X.Y.Z`, refuses an existing tag, bumps `version`, writes
  `CHANGELOG.md` with git-cliff (`cliff.toml`), and creates the tag `v<version>` and the
  GitHub Release.
- Tags and `CHANGELOG.md` releases MUST NOT be made by hand; `release/*` branches MUST NOT
  be created.
- A release tag MUST NOT be deleted and a version number MUST NOT be reused (`AGENTS.md`,
  "Release").
- Commit subjects MUST follow Conventional Commits: `cliff.toml` builds the release notes
  from them and the version-bump check reads the `feat`/`fix` prefix.

Rationale: one release path keeps the tag, the manifest `version` and the changelog in
step; moving or reusing a tag breaks anyone who resolved against it.

### VI. The shared kit and process are not edited here

- `.claude/skills/speckit-*`, `.agents/skills/speckit-*` and the Spec Kit directories
  under `.specify/` MUST match `.specify/speckit-kit.sha256` byte for byte
  (`scripts/check-speckit.sh`, the `speckit` workflow). Changes arrive from
  `spec-kit-galaxio-bootstrap` by `copier update`; only `.specify/memory/` is this
  repository's own.
- The `specify` CLI's `extension`, `preset` and `integration` commands MUST NOT be run
  here.

Rationale: the kit and the process are shared by every repository of the organization;
a local edit forks them silently.

### VII. Least privilege, no secrets

- Workflows MUST keep their declared permissions: `ci` and `speckit` read-only, and only
  `release` with `contents: write`.
- Tokens, keys and credentials MUST NOT be committed; the resolution check takes
  `GITHUB_TOKEN` from the environment only.

Rationale: the release job can push to `main` and tags; any widening of it is a security
change.

### VIII. Test-Driven Development and Documentation-Only Comments (NON-NEGOTIABLE)

- Every behavior change is driven by a test that failed first, run via the verified commands in
  `.specify/memory/tdd-profile.md`: a test exists and has been observed failing, for the right
  reason, before the code that makes it pass; failure output is recorded in
  `specs/<feature>/tdd/cycle-log.md`.
- Test tasks are not optional: `tasks.md` places each behavior's test task before its
  implementation task, and the implementation task is not started until the test is red.
- Tests are never weakened, skipped, deleted, or filtered out to reach green. When a test
  and the code disagree, `spec.md` decides which is wrong.
- Every acceptance criterion in `spec.md` has at least one acceptance test that exercises the
  real entry point.
- Refactoring happens only on a green suite while keeping behavior tests intact.
- Test strength is verified, not assumed: mutation testing on the changed files where a
  mutation tool exists, and a deliberate-mutant spot check where it does not.
- Refactoring never changes a test in the same commit as a behavior change.
- A change to a script under `.github/scripts/` that has a `_test.sh` suite MUST come with a
  case in that suite that fails before and passes after.
- **Documentation-only comments:** Code comments MUST be used strictly for documentation
  attached to packages or declarations (public API docs, docstrings, generated or contract
  documentation) and mandatory tool directives (`// Deprecated:`, `//nolint:` with reason,
  `//go:`, `# shellcheck disable=`, action SHA version pins, or compiler-warning suppressions).
  Explanatory comments inside function, method, or test bodies — whether explaining what or
  why, or excusing hacks, workarounds, or unclear code — are FORBIDDEN: fix the underlying
  code or design so it is self-explanatory. Where code you change holds such a comment, remove
  it and rework the code it excuses.

Rationale: keeping tests ahead of behavior and comments strictly for contracts prevents
unverified script changes and workarounds that hide broken design.

### IX. Declared Consumers and Dependencies

- The consumer is `galaxio-cli`, which reads this repository as its default registry
  (`README.md`, "How resolution works"). The contract is Principle II plus the resolution chain
  registry -> `galaxio-pack.yaml` -> release tag `v<version>` in the pack repository.
- Dependencies are declared in `catalog-info.yaml` `spec.dependsOn` with `galaxio.io/uses.*`
  annotations: `templates-gatling` (the `gatling` pack) and `spec-kit-galaxio-bootstrap`
  (the Spec Kit kit, by `copier update`).
- Adding or removing a pack MUST update `catalog-info.yaml` (`dependsOn` and the
  `galaxio.io/uses.<repo>` annotation) and the "Packs" table of `README.md` in the same
  change.

Rationale: who reads the manifest and what it points to decide what a change can break; an
undeclared relation is one nobody checks.

## Governance

- This constitution supersedes every other practice document in the repository; `AGENTS.md`
  MUST agree with it, and where the two conflict this document wins.
- It is changed by a pull request that the maintainer merges.
- Versioning: MAJOR — a principle is removed or redefined incompatibly; MINOR — a principle is
  added or materially expanded; PATCH — wording with no change of meaning.
- A plan's Constitution Check names only the principles the change touches. An exception to a
  principle MUST be recorded in the plan's Complexity Tracking with an owner and a removal
  date; an exception without both is a violation.

**Version**: 2.1.0 | **Ratified**: 2026-10-20 | **Last Amended**: 2026-12-25
