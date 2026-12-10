# Tutorial: Use a local registry with `galaxio-cli`

In this tutorial, you will create a minimal local registry manifest pointing at a template pack, list its available templates with `galaxio template list`, and scaffold a new project with `galaxio template init` without modifying your global CLI configuration.

This workflow is useful when testing a custom registry index or when an external pack author wants to preview how their pack resolves through `galaxio-cli` before submitting it to the default registry.

## Prerequisites

- `galaxio` (`galaxio-cli`) installed and available on your `PATH`.
- Internet access to GitHub when referencing a `github:` pack source.

## 1. Create a local registry manifest

Create a temporary working directory with a `galaxio-registry.yaml` file inside a `my-registry` subdirectory:

```sh
mkdir -p my-registry
cat <<'EOF' > my-registry/galaxio-registry.yaml
apiVersion: galaxio.io/v1
kind: TemplateRegistry
packs:
  - name: gatling
    source: github:galax-io/templates-gatling
    description: Gatling performance testing templates
EOF
```

Custom local registries do not require a top-level `version` field (though `galaxio-template-registry` itself requires `version` on `main`). If you are testing your own template pack, replace `source` with `github:<owner>/<repo>` (optionally `#<ref>`) or `local:<path-to-pack>`.

## 2. List templates from the local registry

Point `galaxio template list` at your local directory using the `local:` prefix:

```sh
galaxio template list --registry local:./my-registry
```

The CLI reads `./my-registry/galaxio-registry.yaml`, fetches `galaxio-pack.yaml` from each pack's `source`, and prints the available templates (example output):

```text
Pack: gatling
Pack version: 0.16.6
Source: github:galax-io/templates-gatling
Template       Version  Description
scala-sbt      0.4.1    Gatling Scala project with sbt
java-maven     0.4.0    Gatling Java project with Maven
kotlin-maven   0.4.0    Gatling Kotlin project with Maven
scala-gradle   0.4.1    Gatling Scala project with Gradle
java-gradle    0.4.0    Gatling Java project with Gradle
kotlin-gradle  0.4.0    Gatling Kotlin project with Gradle
```

## 3. Scaffold a project from the local registry

Use `galaxio template init` with `<pack>/<template>`, `--registry local:./my-registry`, and `--destination` to render a template into a new directory:

```sh
galaxio template init gatling/scala-sbt \
  --registry local:./my-registry \
  --destination ./demo-project
```

The CLI resolves the pack version from `galaxio-pack.yaml`, downloads the matching `v<version>` tag archive for `github:` sources (or reads files directly for `local:` sources), and renders the project files into `./demo-project`:

```text
Rendered gatling/scala-sbt to ./demo-project (18 files)
```

Verify the generated files:

```sh
ls -la ./demo-project
```

You can also pass template input overrides with `--set Key=Value` or `--values <file>` if the template defines input parameters.

## 4. Clean up

Because `--registry` overrides the registry source for a single command only, your CLI configuration file (`~/.galaxio/config.yaml`) was not modified. Remove the temporary directories when you are done:

```sh
rm -rf my-registry demo-project
```

## Next steps

- [How to test or switch to a custom template registry](../how-to/override-registry.md) — persist a custom registry with `galaxio template configure` or clear the template cache.
- [How to add or update a pack in the registry](../how-to/manage-packs.md) — validate a pack source and register a pack in `galaxio-template-registry`.
- [Manifests reference](../reference/manifests.md) — complete field rules for `galaxio-registry.yaml` and `galaxio-pack.yaml`.
- [CLI commands and resolution reference](../reference/cli-commands.md) — full flag signatures and configuration precedence for `galaxio template`.
