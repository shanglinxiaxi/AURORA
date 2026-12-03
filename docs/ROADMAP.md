# AURORA development roadmap

This roadmap is a sequence of verifiable milestones, not a promise that future work is already implemented.

## Milestone 0 — Repository foundation

- [x] Public repository and Apache-2.0 licensing baseline
- [x] Contribution, security, and technical provenance policies
- [x] Flutter, FastAPI, and Next.js starter structure
- [x] GitHub Actions workflows
- [ ] Green CI on the current default branch
- [ ] Lockfiles and reproducible dependency installation

## Milestone 1 — Reliable local core

- [x] Local task creation and completion in the mobile prototype
- [x] Local memory/note creation in the mobile prototype
- [x] SQLite-backed API development store
- [x] API task create/list/status/delete endpoints
- [ ] Database migration framework and schema versioning
- [ ] Local data export/import
- [ ] Search, filtering, and pagination
- [ ] Automated mobile persistence and migration tests

## Milestone 2 — Secure cloud collaboration

- [ ] Authentication and account/session lifecycle
- [ ] Server-side authorization and tenant isolation
- [ ] PostgreSQL production persistence
- [ ] Idempotent sync protocol and conflict resolution
- [ ] Audit trail for security-sensitive operations
- [ ] Rate limits, request size limits, and operational monitoring

## Milestone 3 — Intelligent capabilities

- [x] Deterministic local intent classifier prototype
- [ ] Model adapter interface and capability negotiation
- [ ] On-device inference proof of concept with measured memory/latency
- [ ] Optional cloud inference adapter
- [ ] Explicit human approval for external actions
- [ ] Evaluation dataset and regression benchmarks

## Milestone 4 — Cross-platform release

- [ ] iOS build and simulator CI
- [ ] Android/iOS device compatibility matrix
- [ ] 6 GB RAM performance baseline on physical devices
- [ ] Accessibility and localization review
- [ ] Signed release pipeline and SBOM
- [ ] Privacy review and production readiness checklist

## Release gates

A milestone is complete only when its acceptance tests pass, documentation matches actual behavior, dependencies and licenses are recorded, and known limitations are published. A workflow file existing in the repository is not evidence of a successful build; CI results must be checked.
