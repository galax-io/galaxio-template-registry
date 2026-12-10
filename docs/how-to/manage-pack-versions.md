# How to pin, inspect, and update pack versions

Pack versions live in each pack repository's `galaxio-pack.yaml`, not in `galaxio-registry.yaml`. Use this guide to check what versions users receive and to release or pin a pack version safely.

## Inspect current pack and template versions

List every resolved pack, pack version, and individual template version from the active registry:

```sh
galaxio template list
```

If you need machine-readable output (for scripts or CI checks), request JSON:

```sh
galaxio template list --output json
```

## Pin a pack to a specific release

To pin what `galaxio template init` downloads for a GitHub-backed pack:

1. In the pack repository (for example `galax-io/templates-gatling`), ensure a Git tag `v<version>` exists (and publish the corresponding GitHub release).
2. In that pack repository's `galaxio-pack.yaml` on `main`, set the top-level `version` field to `<version>` without the `v` prefix:

   ```yaml
   apiVersion: galaxio.io/v1
   kind: TemplatePack
   name: gatling
   version: 0.16.6
   ```

3. Verify the pack resolves cleanly:

   ```sh
   galaxio template validate github:galax-io/templates-gatling
   ```

Do not put a pack's version into `galaxio-registry.yaml`. If you need the registry to read `galaxio-pack.yaml` from a specific branch rather than `main`, update the pack's `source` in `galaxio-registry.yaml` to `github:<owner>/<repo>#<ref>`.

## Roll out a pack update

1. Tag and release the new version `v<new-version>` in the pack repository first, so the tag already exists when `galaxio-pack.yaml` references it.
2. Update `version` in the pack repository's `galaxio-pack.yaml` on `main` to `<new-version>`.
3. Confirm the update appears in `galaxio template list`.

If a user's local machine still renders an older cached copy of the same tag or branch, clear the template cache:

```sh
galaxio template clear-cache
```

## See also

- [Manifests reference](../reference/manifests.md) — schema of `galaxio-pack.yaml` and `galaxio-registry.yaml`.
- [Architecture and resolution chain](../explanation/architecture-and-resolution.md) — why pack versions are decoupled from the registry manifest.
