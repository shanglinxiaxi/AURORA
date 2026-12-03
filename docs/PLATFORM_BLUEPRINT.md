# AURORA Platform Blueprint

**Status:** Architecture baseline — implementation is incremental  
**Scope:** Cross-platform intelligent foundation platform  
**Decision:** Build the complete system skeleton before optimizing individual capabilities.

## 1. Product definition

AURORA is a local-first, cross-platform intelligent foundation platform. It provides a unified application entry point, orchestration core, model/runtime abstraction, memory and knowledge services, tool execution, data services, platform adapters, and optional cloud collaboration.

AURORA is not defined by a specific model, database, UI framework, or inference runtime. Those are replaceable implementations behind stable contracts.

## 2. System map

```text
Experience
  Mobile (Android/iOS) | Web | Desktop | Admin
                         |
                    App Gateway
                         |
                 Intelligence Core
       Intent -> Context -> Plan -> Route -> Response
          |         |       |       |
          |         |       |       +-- Model/Runtime Registry
          |         |       +---------- Tool Orchestrator
          |         +------------------ Memory/Knowledge
          +---------------------------- Policy Engine
                         |
                  Capability Services
   Models | Memory | Tools | Files | Tasks | Notifications
                         |
                Infrastructure Ports
    Storage | Network | Sync | Telemetry | Secure Storage
                         |
                 Platform Adapters
       Android | iOS | Web | Desktop | Cloud
```

Security, privacy, observability, evaluation, and configuration are cross-cutting concerns. They are not optional add-on features.

## 3. Major module responsibilities

| Module | Responsibility | Must not own |
|---|---|---|
| Experience | Input, output, navigation, accessibility | Business rules or model selection |
| App Gateway | Normalize requests and responses; session boundary | Model-specific logic |
| Intelligence Core | Intent, context assembly, planning, routing, response lifecycle | Direct database or platform calls |
| Model & Runtime | Model metadata, capability checks, load/infer/unload | User interface or user data policy |
| Memory & Knowledge | Store, retrieve, rank, cite, and manage knowledge | Task execution |
| Tool Orchestrator | Discover tools, validate arguments, request approval, execute | Silent permission escalation |
| Domain Services | Tasks, files, settings, workflows, notifications | Platform-specific APIs |
| Infrastructure | Persistence, networking, sync, telemetry | Product presentation |
| Platform Adapters | Camera, file picker, notifications, device metrics, secure storage | Cross-platform business policy |
| Cloud Services | Authenticated remote compute, sync, shared state, admin | Required dependency for offline core |
| Governance | Permission policy, audit, privacy, evaluation, release gates | Hidden coupling to one feature |

## 4. Dependency rules

1. Dependencies point inward: UI -> application contracts -> domain contracts -> infrastructure interfaces.
2. Domain and intelligence modules must not import Flutter widgets, HTTP clients, SQLite implementation details, or native platform APIs directly.
3. Platform-specific behavior is exposed through explicit adapter interfaces.
4. Cloud services implement the same application-facing contracts where practical; they do not become mandatory for local workflows.
5. Modules exchange versioned DTOs/events, not internal database rows or UI state.
6. Model providers and inference runtimes are registered implementations, never hard-coded assumptions in orchestration.
7. All external actions pass through policy and permission checks.

## 5. Canonical request lifecycle

1. An experience client submits a normalized request with a request ID, session ID, locale, input modality, and declared permissions.
2. The gateway validates the envelope and applies size/rate limits.
3. The intelligence core classifies the request and determines whether deterministic logic, retrieval, a model, or a tool is required.
4. Context assembly retrieves only relevant memory/knowledge within the request's privacy scope.
5. The planner produces a bounded execution plan with explicit steps and expected outputs.
6. The policy engine checks data access, network use, tool permissions, and confirmation requirements.
7. The router selects an eligible local or explicitly authorized remote runtime.
8. Tool calls are schema-validated and executed through the orchestrator; sensitive or irreversible actions pause for user approval.
9. The response is normalized with status, provenance, errors, and optional citations.
10. The system records privacy-safe telemetry and updates memory only according to user settings and retention policy.

A failure at any stage must return a typed error and preserve enough state for diagnosis or safe retry. Retries must not duplicate non-idempotent actions.

## 6. Shared contracts

Establish versioned contracts for these cross-module concepts:

- RequestEnvelope / ResponseEnvelope
- SessionContext / UserContext
- Intent / Plan / PlanStep
- ModelDescriptor / RuntimeCapabilities / InferenceRequest / InferenceResult
- MemoryRecord / KnowledgeSource / RetrievalResult
- ToolDescriptor / ToolCall / ToolResult / ApprovalRequest
- DeviceProfile / ResourceBudget
- SyncOperation / SyncConflict
- PolicyDecision / AuditEvent / DiagnosticEvent

Contracts define required fields, optional fields, identifiers, timestamps, schema version, error shape, and compatibility rules. Implementations may add private fields but must not silently change public meanings.

## 7. Data ownership and privacy

- Local user data is owned by the local profile and remains usable offline.
- Cloud copies are opt-in and have explicit purpose, retention, and deletion semantics.
- A sync acknowledgement is distinct from a local write.
- Sync operations are versioned and idempotent; conflict outcomes are visible and recoverable.
- Secrets belong in platform secure storage or a managed secret service, never source control.
- Model prompts, retrieved content, files, and tool outputs are untrusted input.
- Telemetry must avoid raw private content by default.
- Memory writes require clear user-facing settings and provenance.

## 8. Cross-platform strategy

Keep shared domain logic and contracts independent from presentation and platform APIs.

- Flutter is the current mobile shell, not the definition of the whole platform.
- Web/admin clients consume the same API contracts.
- Native Android/iOS capabilities are introduced behind adapters.
- Device capabilities are measured where supported; unknown values remain unknown rather than being fabricated.
- Platform-specific optimizations are accepted only when they preserve contract behavior or are explicitly documented as capability differences.

## 9. Delivery sequence

### Phase A — Architecture baseline
- [x] Define product principles and repository boundaries
- [x] Establish initial mobile, server, admin, contracts, and CI projects
- [ ] Publish canonical module map and dependency rules
- [ ] Inventory existing code against target modules
- [ ] Define shared envelope, error, and versioning conventions

### Phase B — End-to-end skeleton
- [ ] Gateway accepts one normalized request
- [ ] Intelligence core executes a deterministic plan
- [ ] Memory retrieval is available through an interface
- [ ] Runtime registry selects a mock/deterministic runtime
- [ ] Response envelope returns typed status and provenance
- [ ] End-to-end tests cover success, rejection, and failure

### Phase C — Replaceable capabilities
- [ ] Add real local inference runtime
- [ ] Add optional cloud inference adapter with explicit consent
- [ ] Add tool registry and approval flow
- [ ] Add memory/knowledge providers behind stable interfaces
- [ ] Add platform device capability adapters

### Phase D — Durable platform services
- [ ] Authentication and authorization
- [ ] Production database and migration strategy
- [ ] Sync protocol, conflict handling, and audit
- [ ] Operational monitoring and privacy-safe diagnostics

### Phase E — Cross-platform validation
- [ ] Android and iOS build and device acceptance
- [ ] Web/admin contract integration
- [ ] 6 GB RAM baseline measurements
- [ ] Performance, energy, privacy, security, and accessibility gates
- [ ] Reproducible release and software bill of materials

## 10. Definition of done

A phase is not complete because files or interfaces exist. Completion requires:

- A runnable vertical slice across the relevant modules.
- Automated tests for normal, boundary, and failure paths.
- Contract and architecture documentation matching actual behavior.
- Dependency and license provenance.
- CI evidence for the exact commit.
- Known limitations and security implications recorded.

## 11. Current implementation boundary

The repository currently contains starter implementations for mobile UI, local task and memory storage, a deterministic rule engine, model capability/routing contracts, an inference runtime interface, a development API, an admin prototype, shared JSON schemas, and CI workflows.

These are foundations, not proof of a complete intelligent platform. Real on-device inference, production identity and authorization, durable cloud persistence, robust synchronization, native device profiling, and production release qualification remain unimplemented until verified by code and tests.

## 12. Architectural risk checks

- **Over-abstraction:** Do not create interfaces without a real cross-module boundary or at least two plausible implementations.
- **Premature optimization:** Do not tune retrieval, model weights, or device-specific performance before end-to-end behavior is measurable.
- **Cloud coupling:** Every cloud feature must have a defined offline behavior or a clear explanation why it cannot work offline.
- **Unsafe autonomy:** Planning does not imply permission to execute. Policy and approval remain separate.
- **False portability:** Shared UI code does not prove native capability parity; validate each platform independently.
- **Unbounded scope:** Keep the first vertical slice deterministic and narrow, then replace mock components one at a time.
