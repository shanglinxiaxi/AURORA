# Security Policy

## Reporting
Do not publish exploitable vulnerability details in a public issue. Use GitHub's private vulnerability reporting/security advisory feature when available.

## Current security posture
This is an early development baseline, not suitable for sensitive or production data. API endpoints do not yet have authentication or authorization. The local prototype does not provide application-level database encryption. Cloud synchronization and conflict handling are not production-ready.

## Contributor requirements
- Never commit credentials, tokens, private keys, personal data, or real user databases.
- Validate and bound all untrusted input.
- Enforce authorization server-side.
- Avoid logging secrets or personal content.
- Require explicit confirmation for external or irreversible actions.
- Add regression tests for security fixes.
