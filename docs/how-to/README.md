# How-to Guides

Task-oriented instructions for configuring `galaxio-cli` against custom registries, managing pack versions, updating `galaxio-registry.yaml`, and cutting releases.

## Using registries and pack versions

Instructions for CLI users and pack maintainers working with registry overrides, version pinning, and local caches.

- [How to test or switch to a custom template registry](override-registry.md) — use `local:` directories, one-off `--registry` overrides, or persistent `galaxio template configure` settings.
- [How to pin, inspect, and update pack versions](manage-pack-versions.md) — inspect live versions, pin `galaxio-pack.yaml` to a release tag, and clear the CLI cache.

## Maintaining `galaxio-template-registry`

Instructions for contributors and maintainers changing the registry manifest or publishing a release.

- [How to add or update a pack in the registry](manage-packs.md) — validate a pack source, bump `galaxio-registry.yaml`, update `catalog-info.yaml` and `README.md`, and run pre-PR checks.
- [How to release a new version of the registry](release-registry.md) — trigger the manual release workflow and verify the generated changelog and GitHub Release.

---

Need exact flag signatures or script parameters? See the [Reference](../reference/README.md).
