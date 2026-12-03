# Contributing to AURORA

Thank you for considering a contribution.

## Before contributing

- Open or review an issue describing the problem or proposed change.
- Keep changes focused and explain their user impact.
- Do not commit credentials, tokens, private keys, personal data, build outputs, or local environment files.

## Development expectations

- Prefer small, reviewable pull requests.
- Add or update tests for behavior changes.
- Document platform-specific behavior and compatibility constraints.
- Preserve offline-first behavior unless a change explicitly requires network access.
- Sensitive or external actions must require clear user authorization.

## Third-party code and references

Do not copy code from another project without verifying its license and complying with its terms. When adapting or incorporating third-party code, record the upstream project, exact version or commit, source URL, license, copyright notices, files affected, and modifications in `docs/TECHNICAL_PROVENANCE.md` and the relevant `NOTICE` or source headers.

Architectural inspiration is not the same as code reuse. Describe design ideas accurately and do not imply affiliation or endorsement.

## Pull requests

Include the motivation, scope, test commands and actual results, compatibility impact, and any migration or security considerations. Mark tests that could not be run; do not claim unexecuted tests passed.

## License

By submitting a contribution, you agree that it is provided under the Apache License 2.0, consistent with the repository license.
