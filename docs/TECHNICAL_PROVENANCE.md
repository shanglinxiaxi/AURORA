# Technical provenance and attribution

AURORA is an independent implementation. It may learn from public standards, published architecture patterns, and open-source ecosystems, but it must not present third-party work as original or imply endorsement.

## Required record for incorporated code

For every third-party code component or adapted code fragment, record:

- Upstream project and author or copyright holder
- Canonical source URL
- Exact release, version, or commit identifier
- License identifier and a copy/link to the license text
- Files or modules incorporated
- Modifications made by AURORA
- Required copyright, NOTICE, patent, and attribution statements
- Any source-distribution, notice, or attribution obligations

Do not merge code when its origin or license cannot be verified. Escalate incompatible, ambiguous, or missing licensing information for review before inclusion.

## Architecture references

Design inspiration, interoperability, and standards references must be described separately from code reuse. A reference entry should state the concept studied, the specific AURORA design decision influenced, and the boundary of what was independently implemented.

## Initial references

The initial AURORA architecture uses common, independently implemented patterns: local-first data ownership, modular platform adapters, explicit synchronization boundaries, and human approval for sensitive actions. These are general design patterns, not claims of code reuse from a specific project.

No source code from Lumine2 or another third-party project is declared as incorporated in the initial repository. If a specific project is later studied or adapted, it must be listed here with its exact source and license before code is merged.

## Dependency inventory

Every application and service must maintain a machine-readable dependency manifest and preserve upstream licenses. Release preparation must generate or review a software bill of materials (SBOM) and verify notices for distributed dependencies.
