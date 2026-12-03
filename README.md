# AURORA

**A lightweight, cross-platform mobile intelligent foundation platform.**

AURORA is an independent open-source project built around a complete local core and optional cloud collaboration. The intended product shape is a mobile application plus a cloud management service. Development prioritizes ordinary mobile devices and treats a 6 GB RAM phone as an initial performance-validation baseline.

> Status: early prototype. The repository contains starter implementations, not a production-ready assistant platform.

## Product principles

- **Local-first:** essential workflows and user-created data remain available without a network connection.
- **Cloud when useful:** remote compute, shared state, and administration are optional extensions rather than prerequisites for basic use.
- **Cross-platform:** shared domain contracts are separated from Android/iOS platform adapters.
- **Resource-aware:** expensive models and background work are loaded on demand and measured against memory, latency, and battery budgets.
- **Human-directed:** sensitive, external, or irreversible actions require explicit user approval.
- **Open and attributable:** third-party code, dependencies, standards, and architectural references must be recorded with their source and license.

## Repository layout

```text
apps/
  mobile/       Flutter mobile prototype
  admin/        Next.js administration console prototype
server/         FastAPI development API with SQLite store
contracts/      Shared JSON Schemas
docs/           Architecture, roadmap, API, and provenance notes
.github/        GitHub Actions workflows
```

## Current capabilities

| Area | Current state |
|---|---|
| Mobile shell | Flutter navigation with Tasks, Memory, and Settings |
| Local tasks | SQLite create/list/complete |
| Local memory | SQLite create/list |
| Local rule engine | Deterministic intent classification prototype |
| API tasks | SQLite-backed create/list/status/delete |
| API memories | SQLite-backed create/list |
| Admin console | Static development status dashboard |
| Shared contracts | Task and Memory JSON Schemas |
| CI | Android, server, and admin workflows; check Actions for current results |

## Development quick start

### Mobile

Install Flutter stable, then:

```bash
cd apps/mobile
flutter pub get
flutter analyze
flutter test
flutter run
```

The Android workflow generates the Android platform wrapper in its ephemeral runner if it is absent. A local Android Studio installation may be used to generate platform files for local device builds.

### API

```bash
cd server
python -m venv .venv
# Activate the environment
pip install -r requirements.txt
PYTHONPATH=. python -m pytest -q
uvicorn app.main:app --reload
```

The API documentation is available at `http://127.0.0.1:8000/docs`. Set `AURORA_DB_PATH` to choose a SQLite development database.

### Admin console

```bash
cd apps/admin
npm install
npm run dev
```

## Compatibility and release status

Android/iOS are the intended mobile targets. Minimum OS versions, device coverage, 6 GB RAM performance, iOS builds, signed releases, and real-device behavior remain unverified until their respective CI and physical-device acceptance checks pass. Do not treat the prototype as a production deployment.

## Security warning

The development API currently has no authentication or authorization. SQLite is a development store. Do not expose it publicly or use it for sensitive or real user data. See [SECURITY.md](SECURITY.md).

## Architecture and attribution

- [Platform blueprint and module boundaries](docs/PLATFORM_BLUEPRINT.md)
- [Architecture overview](docs/ARCHITECTURE.md)
- [2026 intelligence research and model strategy](docs/INTELLIGENCE_RESEARCH_2026.md)
- [Development roadmap](docs/ROADMAP.md)
- [API contracts](docs/API_CONTRACTS.md)
- [Technical provenance and attribution](docs/TECHNICAL_PROVENANCE.md)
- [Contribution guide](CONTRIBUTING.md)

AURORA is independently implemented. Architectural inspiration must be distinguished from copied or adapted code. No third-party source code is declared as incorporated in the initial implementation. Any future reuse must include upstream URL, exact version/commit, license, notices, affected files, and modifications before merging.

## License

Original AURORA contributions are licensed under the Apache License, Version 2.0. Third-party dependencies and incorporated materials retain their own licenses and notices. See [LICENSE](LICENSE) and [NOTICE](NOTICE).
