# Pack Catalog Reference

Catalog of template packs declared in [`galaxio-registry.yaml`](../../galaxio-registry.yaml) on `main`.

## Registered packs

| Name | Source | Description | Declared in `catalog-info.yaml` |
| --- | --- | --- | --- |
| `gatling` | `github:galax-io/templates-gatling` | Gatling performance testing templates | `component:default/templates-gatling` |

## `gatling`

- **Registry entry**: `name: gatling`
- **Source**: `github:galax-io/templates-gatling`
- **Description**: Gatling performance testing templates
- **Pack manifest**: `galax-io/templates-gatling` `galaxio-pack.yaml` (`main` branch)

### Upstream templates in `galax-io/templates-gatling`

Templates are owned and versioned in `galax-io/templates-gatling` (`galaxio-pack.yaml`), not in this repository. At the time of writing (`galaxio-pack.yaml` version `0.16.6`), the upstream pack defines:

| Template reference | Path | Description |
| --- | --- | --- |
| `gatling/scala-sbt` | `scala-sbt` | Gatling Scala project with sbt |
| `gatling/java-maven` | `java-maven` | Gatling Java project with Maven |
| `gatling/kotlin-maven` | `kotlin-maven` | Gatling Kotlin project with Maven |
| `gatling/scala-gradle` | `scala-gradle` | Gatling Scala project with Gradle |
| `gatling/java-gradle` | `java-gradle` | Gatling Java project with Gradle |
| `gatling/kotlin-gradle` | `kotlin-gradle` | Gatling Kotlin project with Gradle |

## See also

- [Manifests reference](manifests.md) — required fields for `galaxio-registry.yaml` and `galaxio-pack.yaml`.
- [CLI commands reference](cli-commands.md) — commands that list and render templates from this catalog.
- [How to add or update a pack](../how-to/manage-packs.md) — steps for adding or changing a pack entry.
