# How to test or switch to a custom template registry

Use a custom registry when developing changes to `galaxio-registry.yaml` locally or when pointing `galaxio-cli` at an alternative registry repository.

## Test a local registry directory without changing your config

Pass `local:` with `--registry` to test uncommitted or local edits to `galaxio-registry.yaml`:

```sh
galaxio template list --registry local:.
```

To initialize a project from a template in that local registry:

```sh
galaxio template init gatling/scala-sbt --registry local:. --destination ./tmp-project
```

If you previously rendered a GitHub-backed pack and want to bypass cached archives, clear the cache first:

```sh
galaxio template clear-cache
```

## Make a one-off check against another GitHub registry

Override the registry for a single command without modifying `~/.galaxio/config.yaml`:

```sh
galaxio template list --registry github:my-org/my-registry
```

To target a non-default branch or tag on GitHub, append `#<ref>`:

```sh
galaxio template list --registry github:my-org/my-registry#feature-branch
```

## Switch the persistent default registry

Persist a custom registry in your CLI configuration file:

```sh
galaxio template configure --registry github:my-org/my-registry
```

Verify which config file and registry source are active:

```sh
galaxio template configure --show
```

To restore the default (`github:galax-io/galaxio-template-registry`), either set it explicitly or remove `template.registry` from the config file printed by `--show`:

```sh
galaxio template configure --registry github:galax-io/galaxio-template-registry
```

## See also

- [CLI commands and resolution reference](../reference/cli-commands.md) — full flag signatures, precedence rules, and `GALAXIO_CONFIG` / `GALAXIO_CACHE_DIR` variables.
- [Manifests reference](../reference/manifests.md) — supported `source` prefixes (`github:`, `local:`, `http(s)://`).
