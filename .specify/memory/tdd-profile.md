---
detected_at: e13a47b
ecosystems: [bash]
default: bash
stacks:
  bash:
    cwd: .
    runner: bash
    single: null
    file: bash {file}
    suite: bash .github/scripts/check-registry-version-bump_test.sh && bash .githooks/post-checkout_test.sh && bash scripts/check-speckit_test.sh
    watch: null
    coverage: null
    mutation: null
    acceptance: null
    property: null
    approval: null
    contract: null
    test_glob: "**/*_test.sh"
    exemplar:
      unit: .github/scripts/check-registry-version-bump_test.sh
      acceptance: null
    helpers: []
verified: [file, suite]
suite_baseline: green
suite_seconds: 7
---

# TDD Stack Profile

## Conventions to match

- Test files live alongside the scripts they verify under `.github/scripts/*_test.sh`, `.githooks/*_test.sh`, and `scripts/*_test.sh`.
- Scripts are invoked via `bash <file>` so tests do not require the executable bit to be set.
- Every suite is hermetic: temporary git repositories are created under `mktemp -d` and cleaned up with `trap 'rm -rf ...' RETURN` or `EXIT`, with no network calls and no writes outside the temp directory.
- Assertions and helpers are defined inline in each test script (for example `assert_success` / `assert_failure_contains` in `.github/scripts/check-registry-version-bump_test.sh`, or `ok` / `bad` / `check` in `.githooks/post-checkout_test.sh` and `scripts/check-speckit_test.sh`). There are no shared helper modules.
- When testing `.github/scripts/check-registry-version-bump.sh`, set `SKIP_FETCH=1 BASE=main` so git compares against the fixture's local `main` branch.
- Unit exemplar to imitate: `.github/scripts/check-registry-version-bump_test.sh`.

## Notes and constraints

- `single` is `null` because standalone bash `*_test.sh` scripts do not accept a test-name filter; running `bash .github/scripts/check-registry-version-bump_test.sh nonexistent_test_name` executes all 7 tests and exits `0`. The TDD loop must run whole test files (`bash {file}`).
- Full hermetic suite (`file` and `suite`) ran in 7 seconds (7 + 16 + 25 = 48 assertions passing), so per-cycle full runs are practical.
- `watch`, `coverage`, `mutation`, `property`, `approval`, and `contract` are `null`: no bash coverage, mutation, property-based, snapshot, or contract test tools are configured in this repository. Deliberate-mutant spot checks substitute for mutation testing.
- `acceptance` is `null`: `.github/scripts/check-registry-resolution.sh` runs in CI's `integration resolution check` job using `yq`, `galaxio-cli`, and live GitHub API/raw endpoints; it was not executed here because `yq` is not installed locally and it calls external services.
- Additional local lint/kit checks verified green: `shellcheck .github/scripts/*.sh`, `shfmt -i 2 -ci -d` on `*.sh` (excluding `.specify`, `.claude/skills`, `.agents/skills`), and `bash scripts/check-speckit.sh`. `actionlint` is not installed locally and runs in CI.
