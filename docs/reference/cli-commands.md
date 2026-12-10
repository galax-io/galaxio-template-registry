# CLI Commands and Resolution Reference

Reference for `galaxio template` commands and configuration paths implemented in `galaxio-cli` (`cmd/galaxio/template.go`, `cmd/galaxio/config.go`, `internal/templatecatalog/catalog.go`).

## Registry resolution precedence

`galaxio template` commands resolve the registry source in this order:

1. `--registry <source>` CLI flag, if non-empty.
2. `template.registry` in the CLI config file (`$GALAXIO_CONFIG`, or `~/.galaxio/config.yaml` by default).
3. Default registry constant: `github:galax-io/galaxio-template-registry`.

## Subcommands

### `galaxio template list`

Lists templates resolved from a registry.

- **Signature**: `galaxio template list [--registry <source>] [-o|--output <format>]`
- **Parameters**:
  - `--registry <source>`: Registry source override (`github:...`, `local:...`, `http(s)://...`).
  - `-o`, `--output <format>`: Output format, `text` or `json` (default: `text`).
- **Behavior**: Reads `galaxio-registry.yaml` from the registry source, then reads `galaxio-pack.yaml` from each pack's `source` (default ref `main` for `github:` sources). In `text` mode, groups output by pack (`Pack`, `Pack version`, `Source`, and a table of `Template`, `Version`, `Description`). If a template entry has no `version`, displays `coming soon` when `path` is empty, otherwise the pack version.
- **Errors**: Returns usage error on unexpected positional arguments or invalid output format; runtime error if registry or pack loading/validation fails.

### `galaxio template configure`

Reads or persists the `template.registry` setting in the CLI config file.

- **Signature**: `galaxio template configure [--registry <source>] [--show]`
- **Parameters**:
  - `--registry <source>`: Writes `template.registry` to the config file.
  - `--show`: Prints `config: <path>` and `registry: <resolved-source>`. (Running with no flags also prints the current configuration.)
- **Defaults**: Config file path is `$GALAXIO_CONFIG` if set, otherwise `~/.galaxio/config.yaml`.

### `galaxio template init`

Finds a template in a registry and renders its files into a destination directory.

- **Signature**: `galaxio template init <template> [--registry <source>] [-d|--destination <dir>] [--values <file>] [--set Key=Value]... [-o|--output <format>]`
- **Parameters**:
  - `<template>`: Required positional argument (`<pack>/<template>`).
  - `--registry <source>`: Registry source override.
  - `-d`, `--destination <dir>`: Target directory (default: `.`).
  - `--values <file>`: YAML file of key/value template inputs.
  - `--set Key=Value`: Repeatable flag overriding a single template input (takes precedence over `--values`).
  - `-o`, `--output <format>`: Output format, `text` or `json` (default: `text`).
- **Behavior**: Resolves `<template>` via `ListTemplates`. If `path` is empty (placeholder), outputs `Template <name> is coming soon` (`status: coming_soon` in JSON) without downloading files. Otherwise, for `github:` pack sources, appends `#v<packVersion>` (stripping any leading `v` from `packVersion`) to construct the archive reference, downloads the ZIP archive from `https://codeload.github.com/<owner>/<repo>/zip/refs/tags/v<packVersion>` (or uses the local cache if `.ready` exists), loads `galaxio-template.yaml`, and renders `files`.
- **Errors**: Usage error if `<template>` is missing or not found (`template not found`), `--set` lacks `Key=Value` format, or `--values` file cannot be read/decoded; runtime error if archive download, validation, or rendering fails.

### `galaxio template validate`

Validates a template pack source and each referenced `galaxio-template.yaml` (skipping entries with empty `path`).

- **Signature**: `galaxio template validate <source> [-o|--output <format>]`
- **Parameters**:
  - `<source>`: Required pack source (for example `github:galax-io/templates-gatling` or `local:./path/to/pack`).
  - `-o`, `--output <format>`: Output format, `text` or `json` (default: `text`).

### `galaxio template clear-cache`

Removes the local template archive cache directory.

- **Signature**: `galaxio template clear-cache`
- **Output**: Prints `Cleared template cache: <path>` (suppressed with `--quiet`).

## Environment variables and cache layout

| Variable | Purpose | Default |
| --- | --- | --- |
| `GALAXIO_CONFIG` | Path to CLI YAML configuration file. | `~/.galaxio/config.yaml` |
| `GALAXIO_CACHE_DIR` | Base directory for CLI caches; template sources are stored under `<GALAXIO_CACHE_DIR>/templates/sources/<sha256>`. | `<UserCacheDir>/galaxio/templates/sources/<sha256>` |

## See also

- [How to override the default registry](../how-to/override-registry.md) — practical steps for testing local or custom registries.
- [How to pin, inspect, and update pack versions](../how-to/manage-pack-versions.md) — version workflow across pack repositories and the CLI cache.
- [Architecture and resolution chain](../explanation/architecture-and-resolution.md) — explanation of why manifest discovery and archive rendering use separate refs.
