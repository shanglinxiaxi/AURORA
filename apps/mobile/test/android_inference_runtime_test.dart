import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aurora_mobile/core/intelligence/android_inference_runtime.dart';
import 'package:aurora_mobile/core/intelligence/inference_runtime.dart';
import 'package:aurora_mobile/core/intelligence/model_capability.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('aurora/inference');

  tearDown(() {
    channel.setMockMethodCallHandler(null);
  });

  test('reports unavailable when native engine is not installed', () async {
    channel.setMockMethodCallHandler((call) async => {
          'available': false,
          'runtimeId': 'none',
        });
    final runtime = AndroidInferenceRuntime(channel: channel);
    expect(await runtime.isAvailable(), isFalse);
  });

  test('does not claim a model loaded when native side rejects it', () async {
    channel.setMockMethodCallHandler((call) async => {
          'loaded': false,
          'message': 'engine missing',
        });
    final runtime = AndroidInferenceRuntime(channel: channel);
    const model = ModelCapability(
      id: 'tiny-test',
      runtime: RuntimeKind.liteRtLm,
      modalities: {ModelModality.text},
      estimatedMemoryMb: 512,
      estimatedLatencyMs: 1000,
      qualityScore: 1,
      energyScore: 4,
      licenseId: 'Apache-2.0',
      licenseVerified: true,
      modelPath: '/models/tiny-test.litertlm',
    );
    expect(
      () => runtime.load(model),
      throwsA(isA<RuntimeException>()),
    );
  });

  test('rejects remote models on the local Android bridge', () async {
    final runtime = AndroidInferenceRuntime(channel: channel);
    const model = ModelCapability(
      id: 'remote',
      runtime: RuntimeKind.remote,
      modalities: {ModelModality.text},
      estimatedMemoryMb: 100,
      estimatedLatencyMs: 100,
      qualityScore: 5,
      energyScore: 5,
      licenseId: 'reviewed',
      licenseVerified: true,
      requiresNetwork: true,
    );
    expect(
      () => runtime.load(model),
      throwsA(isA<RuntimeException>()),
    );
  });

  test('rejects unverified model licenses before platform call', () async {
    final runtime = AndroidInferenceRuntime(channel: channel);
    const model = ModelCapability(
      id: 'unverified',
      runtime: RuntimeKind.liteRtLm,
      modalities: {ModelModality.text},
      estimatedMemoryMb: 512,
      estimatedLatencyMs: 1000,
      qualityScore: 1,
      energyScore: 4,
      licenseId: 'unknown',
      licenseVerified: false,
    );
    expect(
      () => runtime.load(model),
      throwsA(isA<RuntimeException>()),
    );
  });
}
