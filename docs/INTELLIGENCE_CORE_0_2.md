# AURORA Intelligence Core 0.2

## Objective

Introduce a stable, cross-runtime inference contract before integrating any native model engine. The application layer must not depend on a particular native engine or cloud provider directly.

## Implemented

- Typed model capability record: modality, runtime, memory and latency estimates, quality and energy scores, license verification, network requirement.
- Device/request-aware model router with hard eligibility constraints and weighted utility ranking.
- Runtime interface covering availability, model load, generation, and unload.
- Automated tests for budget rejection, license gate, explicit cloud consent, and weighted selection.

## Runtime selection policy

The router uses a transparent baseline utility function: quality 50%, latency efficiency 20%, memory efficiency 20%, energy score 10%. These are provisional engineering weights, not universal truths. They must be tuned against the target workload and real-device measurements. Hard constraints always take precedence over score.

## Integration boundary

Native engines are not yet linked. A concrete adapter must implement the inference runtime contract and report measured resource use. Do not register a model as production-ready from model-card claims alone.

## Next validation gates

1. Add device profiling and measured resource telemetry.
2. Add adapter smoke tests on Android and iOS.
3. Benchmark candidate models with fixed prompts, context lengths, quantization, and thermal conditions.
4. Verify each model checkpoint's license and redistribution terms.
5. Only then choose a default model for 6 GB RAM devices.

## Failure behavior

- No eligible model: return no selection; do not silently bypass privacy, memory, latency, or license constraints.
- Runtime unavailable: allow caller to choose a different eligible runtime.
- Cloud inference: require explicit per-request network consent.
- Model load failure: unload partial resources and surface a typed runtime error.
