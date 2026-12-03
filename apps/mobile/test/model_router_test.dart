import 'package:flutter_test/flutter_test.dart';
import 'package:aurora_mobile/core/intelligence/model_capability.dart';
import 'package:aurora_mobile/core/intelligence/model_router.dart';

void main() {
  const router = ModelRouter();
  const device = DeviceProfile(
    availableMemoryMb: 1800,
    maxLatencyMs: 5000,
    networkAvailable: false,
  );

  const request = IntelligenceRequest(
    modality: ModelModality.text,
    memoryBudgetMb: 1200,
    latencyBudgetMs: 4000,
  );

  const small = ModelCapability(
    id: 'local-small',
    runtime: RuntimeKind.llamaCpp,
    modalities: {ModelModality.text},
    estimatedMemoryMb: 700,
    estimatedLatencyMs: 2500,
    qualityScore: 3.7,
    energyScore: 4.2,
    licenseId: 'Apache-2.0',
    licenseVerified: true,
  );

  const capable = ModelCapability(
    id: 'local-capable',
    runtime: RuntimeKind.execuTorch,
    modalities: {ModelModality.text, ModelModality.vision},
    estimatedMemoryMb: 1100,
    estimatedLatencyMs: 3500,
    qualityScore: 4.6,
    energyScore: 3.8,
    licenseId: 'Apache-2.0',
    licenseVerified: true,
  );

  test('selects the best eligible candidate by weighted utility', () {
    final selected = router.select(
      candidates: [small, capable],
      device: device,
      request: request,
    );
    // Under the current weights, the smaller and faster model wins overall.
    expect(selected?.id, 'local-small');
  });

  test('rejects candidates exceeding memory or latency budgets', () {
    final selected = router.select(
      candidates: [
        capable,
        const ModelCapability(
          id: 'too-large',
          runtime: RuntimeKind.mlcLlm,
          modalities: {ModelModality.text},
          estimatedMemoryMb: 2400,
          estimatedLatencyMs: 1000,
          qualityScore: 5,
          energyScore: 4,
          licenseId: 'Apache-2.0',
          licenseVerified: true,
        ),
      ],
      device: device,
      request: request,
    );
    expect(selected?.id, 'local-capable');
  });

  test('never selects unverified licenses when verification is required', () {
    const unverified = ModelCapability(
      id: 'unknown-license',
      runtime: RuntimeKind.remote,
      modalities: {ModelModality.text},
      estimatedMemoryMb: 100,
      estimatedLatencyMs: 100,
      qualityScore: 5,
      energyScore: 5,
      licenseId: 'unknown',
      licenseVerified: false,
    );
    expect(
      router.select(
        candidates: [unverified],
        device: device,
        request: request,
      ),
      isNull,
    );
  });

  test('cloud candidate requires explicit request consent and network', () {
    const cloud = ModelCapability(
      id: 'cloud-model',
      runtime: RuntimeKind.remote,
      modalities: {ModelModality.text},
      estimatedMemoryMb: 100,
      estimatedLatencyMs: 100,
      qualityScore: 5,
      energyScore: 5,
      licenseId: 'provider-terms-reviewed',
      licenseVerified: true,
      requiresNetwork: true,
    );
    expect(
      router.select(candidates: [cloud], device: device, request: request),
      isNull,
    );
    const consented = IntelligenceRequest(
      modality: ModelModality.text,
      memoryBudgetMb: 1200,
      latencyBudgetMs: 4000,
      allowNetwork: true,
    );
    expect(
      router.select(
        candidates: [cloud],
        device: const DeviceProfile(
          availableMemoryMb: 1800,
          maxLatencyMs: 5000,
          networkAvailable: true,
        ),
        request: consented,
      )?.id,
      'cloud-model',
    );
  });
}
