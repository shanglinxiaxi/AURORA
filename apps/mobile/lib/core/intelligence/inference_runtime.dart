import 'model_capability.dart';

class InferenceRequest {
  const InferenceRequest({
    required this.prompt,
    this.systemPrompt,
    this.maxOutputTokens = 512,
    this.temperature = 0.2,
  });

  final String prompt;
  final String? systemPrompt;
  final int maxOutputTokens;
  final double temperature;
}

class InferenceResult {
  const InferenceResult({
    required this.text,
    required this.runtimeId,
    required this.elapsedMilliseconds,
    required this.inputTokens,
    required this.outputTokens,
  });

  final String text;
  final String runtimeId;
  final int elapsedMilliseconds;
  final int inputTokens;
  final int outputTokens;
}

abstract interface class InferenceRuntime {
  RuntimeKind get kind;
  Future<bool> isAvailable();
  Future<void> load(ModelCapability model);
  Future<InferenceResult> generate(InferenceRequest request);
  Future<void> unload();
}

class RuntimeException implements Exception {
  const RuntimeException(this.message);
  final String message;

  @override
  String toString() => 'RuntimeException: $message';
}
