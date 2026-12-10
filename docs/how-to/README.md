# How-to Guides

Task-oriented instructions for configuring `galaxio-cli` against custom registries, managing pack versions, and updating `galaxio-registry.yaml`.

## Using registries and pack versions

Instructions for CLI users and pack maintainers working with registry overrides, version pinning, and local caches.

- [How to test or switch to a custom template registry](override-registry.md) — use `local:` directories, one-off `--registry` overrides, or persistent `galaxio template configure` settings.
- [How to pin, inspect, and update pack versions](manage-pack-versions.md) — inspect live versions, pin `galaxio-pack.yaml` to a release tag, and clear the CLI cache.

## Adding or updating registry packs

Instructions for pack authors and contributors changing `galaxio-registry.yaml`.

- [How to add or update a pack in the registry](manage-packs.md) — validate a pack source, update `galaxio-registry.yaml`, and test locally with `galaxio-cli`.

---

Need exact flag signatures? See the [Reference](../reference/README.md). Contributing a PR to this repository? See [CONTRIBUTING.md](../../CONTRIBUTING.md).
