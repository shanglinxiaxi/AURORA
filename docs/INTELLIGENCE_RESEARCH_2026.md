# AURORA Intelligence Architecture Research (2026-12)

Status: research-backed proposal. This document does not claim that candidate runtimes or models are already integrated or benchmarked on AURORA target devices.

## 1. Executive decision

Do not build AURORA around one giant model or one model family. Build a policy-routed, local-first hybrid intelligence system:

1. Deterministic code handles exact, structured, safety-sensitive, and repeatable operations.
2. A small on-device language model handles low-latency private language tasks when the device can support it.
3. Retrieval supplies user/project facts; the model is not the source of truth for stored facts.
4. Cloud models are optional escalation for tasks that exceed local capability or resource limits.
5. Every model, route, and retrieval change is accepted only after task-specific evaluation on target devices.

This is the most defensible optimum for the known constraints: cross-platform, local-first, cloud-assisted, ordinary phones, and a 6 GB RAM validation baseline. There is no universally optimal model independent of workload, device, license, and latency budget.

## 2. Open technology landscape

### On-device inference runtimes

| Technology | Strengths | Risks / constraints | AURORA decision |
|---|---|---|---|
| ExecuTorch | PyTorch-native edge stack; Android and Apple runtimes; quantized LLM and multimodal integrations; C++/Kotlin/Swift interfaces | Export/operator/backend compatibility must be validated per model; some APIs are experimental | Primary cross-platform runtime candidate; integrate behind an adapter and pin stable releases |
| LiteRT-LM / LiteRT | Google edge stack; Kotlin/Swift/C++/JS paths; Android CPU/GPU and platform accelerator options | Model conversion and runtime compatibility are specific; accelerator paths need device validation | Android optimization candidate; do not make it the only runtime |
| llama.cpp | GGUF ecosystem, quantized CPU inference, Android support, broad model compatibility | Native build/ABI and memory tuning; features and performance vary by backend/model | Portable fallback and benchmark baseline |
| MLC LLM | ML compilation, Android/iOS, WebGPU/WASM, unified engine | Build/model packaging and device-specific backend testing add complexity | Alternative runtime only when measured wins justify it |

### Candidate model families

These are evaluation candidates, not an asserted winner:

- LFM2.5-1.2B family: edge-oriented hybrid architecture; instruct, thinking, Japanese, vision-language, and audio variants are listed. Useful candidate for local language tasks and Japanese evaluation. The base checkpoint's model card reports an other license; verify exact checkpoint license and terms before distribution.
- Qwen3.5-0.8B: Apache-2.0 model card; small parameter footprint and hybrid Gated DeltaNet/Gated Attention design. The base checkpoint is not a chat-tuned assistant; choose an instruction-tuned checkpoint for user-facing chat and verify runtime/export compatibility.
- Gemma 4 E2B: mobile-targeted multimodal family with text/image/audio/video capabilities listed by model documentation. Check exact model terms, runtime support, and quantized-device memory before shipping.
- Mamba-3 / state-space and hybrid attention: important research direction for sequence efficiency and state tracking. Treat as research candidate until exact checkpoint, mobile kernels, and real-device results are available.

A 0.8B–1.2B model is a sensible first mobile test band, not a fixed production choice. The 6 GB device budget includes the OS, Flutter UI, database, runtime, KV cache, and other apps—not just model weights.

## 3. Recommended model topology

| Task class | Default executor | Escalation |
|---|---|---|
| CRUD, arithmetic, date/time, schema validation, permission checks | Deterministic local code | Never use an LLM to decide correctness |
| Intent classification, short rewrite, tagging, simple extraction | Rules first; small local model if ambiguity remains | Cloud only when user permits and local confidence is insufficient |
| Personal/project memory question | Local structured/keyword retrieval, then vector retrieval if useful | Cloud generation over retrieved evidence |
| Complex planning, multi-step reasoning, coding/research | Cloud model or user-selected capable model | Ask permission when data leaves device |
| Image/audio/video perception | Dedicated task-specific model/runtime | Cloud only when local capability is unavailable and consented |
| External or irreversible action | Policy engine plus explicit confirmation | Model may propose, never self-authorize |

Execution flow:

Input → normalize/modality → privacy/safety policy → deterministic recognizer → retrieve evidence → estimate complexity/device capability → filter compatible executors → choose Pareto-efficient route → execute under budget → validate schema/evidence → confidence gate → answer, clarify, or consented escalation.

The model does not control the policy engine. Tool calls are schema-validated and require capability-specific authorization.

## 4. Mathematical routing policy

Use constrained multi-objective optimization rather than "always use the biggest model" or one uncalibrated confidence score.

For candidate executor m, measure:

- Q_m(x): task-specific quality on held-out examples
- L_m(x): end-to-end latency, including model loading and retrieval
- E_m(x): energy/battery cost
- M_m(x): peak incremental memory
- C_m(x): monetary/cloud cost
- P_m(x): privacy exposure penalty
- R_m(x): reliability / schema-validity rate

First apply hard constraints: supported modality and schema; compatible runtime; acceptable model license; memory, latency, network, and privacy requirements; and safety authorization.

Then retain the Pareto frontier. Discard any candidate that is no better in quality, latency, energy, memory, cost, privacy, and reliability than another candidate.

Among remaining candidates, select by task-specific utility:

U(m|x) = wQ*Q + wR*R - wL*L - wE*E - wM*M - wC*C - wP*P

Weights are policy configuration, not universal constants. Normalize metrics using observed target-device distributions. A high quality score must never override a hard privacy or safety constraint.

If calibrated success probability is below the task threshold, do not silently guess: retrieve more evidence, ask a clarification, or escalate with consent. Calibrate confidence on held-out data per task; raw model self-reported confidence is not calibration.

## 5. Memory and retrieval

Start with the existing SQLite database and add retrieval in stages:

1. Structured memory: typed facts/events with source, timestamp, scope, confidence/provenance, and retention policy. Exact filters remain authoritative.
2. SQLite FTS5 / BM25: low-cost lexical retrieval for names, IDs, dates, exact phrases, and domain terms.
3. Dense vectors: optional semantic retrieval using a small multilingual embedding model; store model/version metadata with each vector.
4. Hybrid fusion: combine lexical and dense rankings using Reciprocal Rank Fusion (RRF), initially without neural reranking.
5. Reranking: add a compact cross-encoder only if AURORA evaluation shows meaningful quality gain relative to latency and memory.
6. Answer grounding: return evidence IDs/snippets and distinguish retrieved facts from model inference.

Do not assume hybrid retrieval or reranking always improves results. 2026 comparisons show outcomes depend on corpus and query type; exact numeric/document tasks can favor lexical methods, while other corpora benefit from hybrid retrieval and reranking. Measure on AURORA's own data.

Vector storage candidates:
- Keep SQLite as system of record.
- Evaluate SQLite-Vector (Apache-2.0, SIMD and quantized scans; upstream claims a 30 MB default profile) against sqlite-vec (small C extension, but pre-v1 with breaking changes).
- Do not add a native extension until Android/iOS packaging, ABI coverage, migration, and license checks pass. FTS5 is the baseline fallback.

## 6. Evaluation before model selection

Create an AURORA task set with these tracks:

- Intent/routing: macro-F1, confusion matrix, false escalation, false local execution
- Structured extraction: exact match, field-level precision/recall, JSON schema validity
- Reasoning: task-specific correctness; math answers symbolically checked where possible
- Memory: retrieval Recall@k, MRR, nDCG, temporal accuracy, contradiction/conflict resolution
- Tool use: exact action arguments, authorization violations, idempotency, completion rate
- Robustness: ambiguous prompts, multilingual inputs, prompt injection in retrieved documents, malformed output
- Device: cold-start, time-to-first-token, decode tokens/sec, peak RSS, battery/task, thermal throttling
- Privacy: data sent off-device by task class, consent compliance, deletion/export behavior

Use public evaluation resources as references, including MemoryAgentBench and Agent Memory Leaderboard for memory, and real-device mobile inference leaderboards for speed/memory. Public benchmark numbers are not interchangeable unless quantization, runtime, context length, prompts, hardware, and scoring rules match.

Every model candidate must be tested at the same quantization, context window, prompt, decoding settings, and device conditions. Report median and p95 latency, peak memory, quality, and energy where measurable. Prefer Pareto-optimal candidates, not one leaderboard rank.

## 7. Initial benchmark matrix

| Candidate | Primary test | First decision |
|---|---|---|
| LFM2.5-1.2B-Instruct | Local intent, rewrite, extraction, Japanese/English | Include in first edge benchmark |
| Qwen3.5-0.8B Instruct | Multilingual instructions, structured output, latency | Include if instruction checkpoint and runtime conversion are verified |
| Gemma 4 E2B | Multimodal capability vs memory/startup | Separate multimodal experiment, not default always-loaded model |
| Mamba-3 checkpoint | Streaming/state-tracking and memory efficiency | Research-only until mobile runtime path is proven |
| Cloud model adapter | Hard reasoning and research | Optional remote tier with explicit privacy/consent |

## 8. Phased implementation

### Phase A — architecture and measurable baseline
- Add model capability, runtime adapter, task policy, evaluation case, and inference telemetry contracts.
- Keep current deterministic rule engine as safe baseline.
- Add no model weights to the APK.

### Phase B — retrieval and memory quality
- Add provenance-aware structured memory and FTS5 search.
- Build memory benchmark fixtures.
- Evaluate vector extension only after baseline quality is measured.

### Phase C — edge inference proof of concept
- Integrate one runtime adapter behind a platform channel.
- Benchmark LFM2.5 and Qwen small instruction checkpoints on representative Android hardware.
- Add model download, checksum verification, storage quota, explicit user opt-in, and unload controls.
- Model files remain separate from APK and are never loaded automatically at startup.

### Phase D — adaptive orchestration
- Implement hard constraints, Pareto filtering, calibrated task thresholds, and cloud escalation.
- Add replayable regression tests and model/runtime compatibility matrix.

### Phase E — release readiness
- SBOM, license review, model card/terms archive, privacy review, abuse testing, physical-device validation, and signed release pipeline.

## 9. Non-goals and safeguards

- No training a foundation model from scratch at this stage.
- No claim that parameter count alone predicts quality or speed.
- No automatic upload of personal memory to a cloud model.
- No agent self-granting permissions or executing irreversible actions.
- No shipping unverified weights, custom kernels, or native extensions.
- No "best model" claim without reproducible AURORA benchmarks.

## 10. Research references

- ExecuTorch: https://github.com/pytorch/executorch
- LiteRT-LM: https://github.com/google-ai-edge/LiteRT-LM
- LiteRT: https://github.com/google-ai-edge/litert
- llama.cpp Android: https://github.com/ggml-org/llama.cpp/blob/master/docs/android.md
- MLC LLM: https://github.com/mlc-ai/mlc-llm
- Awesome Mobile LLMs: https://github.com/stevelaskaridis/awesome-mobile-llm
- LFM2.5 announcement: https://www.liquid.ai/blog/introducing-lfm2-5-the-next-generation-of-on-device-ai
- Qwen3.5-0.8B model card: https://huggingface.co/Qwen/Qwen3.5-0.8B
- Gemma 4 model family: https://gemma.ai/models/
- Mamba-3 ICLR 2026: https://proceedings.iclr.cc/paper_files/paper/2026/hash/8abd2043b71a074278d5f687947bff9c-Abstract-Conference.html
- MemoryAgentBench: https://github.com/HUST-AI-HYZ/MemoryAgentBench
- Agent Memory Leaderboard: https://github.com/AML-memory/agent-memory-leaderboard
- SQLite-Vector: https://github.com/sqliteai/sqlite-vector
- sqlite-vec: https://github.com/asg017/sqlite-vec
- DeviceMark on-device LLM methodology: https://devicemark.github.io/
