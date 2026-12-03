# AURORA architecture overview

## Product direction

AURORA is a lightweight, cross-platform mobile intelligent foundation platform. The product is designed around a complete local core with optional cloud collaboration for tasks that benefit from remote compute, shared state, or administration.

## Architectural principles

1. Local-first: core user data and essential workflows remain usable without a network connection.
2. Modular: capabilities communicate through explicit contracts rather than hidden cross-module dependencies.
3. Resource-aware: expensive models and background work are loaded on demand, with memory and battery budgets.
4. Cross-platform: shared business logic is separated from platform-specific capabilities.
5. Secure by default: secrets are not stored in source control; sensitive actions require user authorization.
6. Observable: operations expose structured logs and diagnosable failure states without leaking private data.

## Logical layers

- Experience layer: mobile application and web administration interface.
- Application layer: tasks, memory, settings, orchestration, and user-approved actions.
- Domain layer: stable entities, policies, and use-case contracts.
- Infrastructure layer: local persistence, synchronization, network clients, and model runtimes.
- Platform adapters: camera, files, notifications, background execution, and secure storage.
- Cloud services: authenticated APIs, durable storage, synchronization, and administrative operations.

## Data ownership and synchronization

The mobile client is the source of truth for locally created offline data until synchronization is acknowledged. Sync operations must be idempotent, versioned, retryable, and explicit about conflict outcomes. The first prototype does not yet provide production-grade conflict resolution or durable cloud persistence.

## AI execution

Model inference is an optional capability behind a stable interface. Small deterministic rules may run locally. Larger models should be selected by device capability and loaded only when needed. The initial prototype does not claim production on-device model inference or autonomous execution.

## Security boundaries

- Use platform secure storage for credentials.
- Never commit API keys, access tokens, signing keys, or personal data.
- Enforce authorization on the server, not only in the client.
- Require user confirmation before external or irreversible actions.
- Treat imported files, model outputs, and remote content as untrusted input.

## Current implementation status

This document describes the target architecture, not a claim that all layers are implemented. Production authentication, database migrations, durable cloud storage, robust synchronization, real model inference, observability, and release signing remain future work until covered by code and tests.
