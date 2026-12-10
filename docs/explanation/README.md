# Explanation

Background and design rationale behind `galaxio-template-registry`, its multi-repository resolution model, and its versioning workflow.

## Architecture and versioning

Discussions of why the registry behaves the way it does and the trade-offs behind its contracts.

- [About the architecture and resolution chain](architecture-and-resolution.md) — why the registry stores pointers instead of templates, system context diagram, and why discovery reads `main` while rendering downloads tags.
- [About versioning and releases](versioning-and-releases.md) — why pull requests bump `galaxio-registry.yaml`, how commit prefixes tie into changelog generation, and why separate release branches are not used.

---

Ready to apply these concepts? See the [How-to guides](../how-to/README.md) or [Reference](../reference/README.md).
