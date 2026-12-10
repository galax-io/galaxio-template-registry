# Tutorial: Register a pack and verify registry checks locally

In this tutorial we will add a sample pack entry to `galaxio-registry.yaml` in a disposable branch, observe the version-bump check fail and then pass, and run the repository's local verification scripts.

We use a local branch without pushing so we can see every check in action safely.

## 1. Create a working branch from `main`

In a local clone of `galaxio-template-registry` with `main` checked out, we create a new branch for our change:

```sh
git checkout -b feat/add-example-pack main
```

We should see Git confirm the branch switch:

```text
Switched to a new branch 'feat/add-example-pack'
```

Next, we inspect the current manifest:

```sh
cat galaxio-registry.yaml
```

The output shows the existing `gatling` pack and the current `version`:

```yaml
apiVersion: galaxio.io/v1
kind: TemplateRegistry
version: 1.0.3
packs:
  - name: gatling
    source: github:galax-io/templates-gatling
    description: Gatling performance testing templates
```

## 2. Add a pack entry without bumping `version`

We append a new `example` pack entry to `galaxio-registry.yaml` while leaving `version` at `1.0.3`:

```sh
cat <<'EOF' > galaxio-registry.yaml
apiVersion: galaxio.io/v1
kind: TemplateRegistry
version: 1.0.3
packs:
  - name: gatling
    source: github:galax-io/templates-gatling
    description: Gatling performance testing templates
  - name: example
    source: github:example-org/templates-example
    description: Example project templates
EOF
git add galaxio-registry.yaml
git commit -m "feat(example): add example pack"
```

Now we run the version-bump check against `main` (skipping `git fetch` because we are testing locally):

```sh
SKIP_FETCH=1 BASE=main bash .github/scripts/check-registry-version-bump.sh
```

Notice that the script exits with a failure (`1`) and prints:

```text
galaxio-registry.yaml changed but version stayed 1.0.3.
Bump version and use a feat/fix commit prefix.
```

This fails because every pull request that modifies `galaxio-registry.yaml` must advance its `version` field — see [About versioning and releases](../explanation/versioning-and-releases.md).

## 3. Bump the minor version and re-run the check

Because our commit uses the `feat` prefix, the version-bump check expects a minor bump (`1.0.3` to `1.1.0`). We update `version` in `galaxio-registry.yaml`, amend our commit, and re-run the script:

```sh
cat <<'EOF' > galaxio-registry.yaml
apiVersion: galaxio.io/v1
kind: TemplateRegistry
version: 1.1.0
packs:
  - name: gatling
    source: github:galax-io/templates-gatling
    description: Gatling performance testing templates
  - name: example
    source: github:example-org/templates-example
    description: Example project templates
EOF
git add galaxio-registry.yaml
git commit --amend --no-edit
SKIP_FETCH=1 BASE=main bash .github/scripts/check-registry-version-bump.sh
```

This time the command exits with status `0` and produces no error output.

## 4. Run the test suite and repository checks

We now run the hermetic test suite for the version-bump script:

```sh
bash .github/scripts/check-registry-version-bump_test.sh
```

The suite creates temporary Git repositories and prints seven passing cases:

```text
Switched to a new branch 'feature'
PASS non-registry change does not require bump
Switched to a new branch 'feature'
PASS registry change without version bump fails
Switched to a new branch 'feature'
PASS feat change with minor bump passes
Switched to a new branch 'feature'
PASS feat change with patch bump fails
Switched to a new branch 'feature'
PASS fix change with patch bump passes
Switched to a new branch 'feature'
PASS fix change with minor bump fails
Switched to a new branch 'feature'
PASS missing version field fails

All tests passed
```

Finally, we verify that the shared Spec Kit files were not altered:

```sh
bash scripts/check-speckit.sh
```

We should see:

```text
check-speckit: the Spec Kit kit is the template's
```

## 5. Clean up our practice branch

We return to `main` and delete the practice branch:

```sh
git checkout main
git branch -D feat/add-example-pack
```

## Next steps

- When adding a real pack for a pull request, follow [How to add or update a pack in the registry](../how-to/manage-packs.md) to update `catalog-info.yaml` and `README.md` and run the live resolution check.
- Read [Manifests reference](../reference/manifests.md) for all fields allowed in `galaxio-registry.yaml` and `galaxio-pack.yaml`.
