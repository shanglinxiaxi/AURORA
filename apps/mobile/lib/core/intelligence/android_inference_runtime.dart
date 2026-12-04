import 'package:flutter/services.dart';
import 'inference_runtime.dart';
import 'model_capability.dart';

/// Android platform-channel adapter. The native side reports unavailable until
/// a concrete inference engine is installed; this adapter never fakes output.
class AndroidInferenceRuntime implements InferenceRuntime {
  AndroidInferenceRuntime({
    MethodChannel? channel,
  }) : _channel = channel ?? const MethodChannel('aurora/inference');

  final MethodChannel _channel;

  @override
  RuntimeKind get kind => RuntimeKind.liteRtLm;

  @override
  Future<bool> isAvailable() async {
    try {
      final result = await _channel.invokeMapMethod<String, Object?>(
        'getRuntimeStatus',
      );
      return result?['available'] == true;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<void> load(ModelCapability model) async {
    _validateModel(model);
    try {
      final result = await _channel.invokeMapMethod<String, Object?>(
        'loadModel',
        {'modelId': model.id, 'licenseId': model.licenseId, 'modelPath': model.modelPath},
      );
      if (result?['loaded'] != true) {
        throw RuntimeException(
          result?['message'] as String? ?? 'Native inference runtime unavailable.',
        );
      }
    } on MissingPluginException {
      throw const RuntimeException('Android inference bridge is not installed.');
    } on PlatformException catch (error) {
      throw RuntimeException(error.message ?? error.code);
    }
  }

  @override
  Future<InferenceResult> generate(InferenceRequest request) async {
    if (request.prompt.trim().isEmpty) {
      throw const RuntimeException('Prompt must not be blank.');
    }
    if (request.maxOutputTokens < 1 || request.maxOutputTokens > 4096) {
      throw const RuntimeException('maxOutputTokens must be between 1 and 4096.');
    }
    try {
      final result = await _channel.invokeMapMethod<String, Object?>(
        'generate',
        {
          'prompt': request.prompt,
          'systemPrompt': request.systemPrompt,
          'maxOutputTokens': request.maxOutputTokens,
          'temperature': request.temperature,
        },
      );
      if (result == null || result['text'] is! String) {
        throw const RuntimeException('Native runtime returned an invalid result.');
      }
      return InferenceResult(
        text: result['text'] as String,
        runtimeId: result['runtimeId'] as String? ?? kind.name,
        elapsedMilliseconds: result['elapsedMilliseconds'] as int? ?? 0,
        inputTokens: result['inputTokens'] as int? ?? 0,
        outputTokens: result['outputTokens'] as int? ?? 0,
      );
    } on MissingPluginException {
      throw const RuntimeException('Android inference bridge is not installed.');
    } on PlatformException catch (error) {
      throw RuntimeException(error.message ?? error.code);
    }
  }

  @override
  Future<void> unload() async {
    try {
      await _channel.invokeMethod<void>('unloadModel');
    } on MissingPluginException {
      // No native engine is installed; unload is an idempotent no-op.
    } on PlatformException catch (error) {
      throw RuntimeException(error.message ?? error.code);
    }
  }

  void _validateModel(ModelCapability model) {
    if (!model.licenseVerified) {
      throw const RuntimeException('Model license has not been verified.');
    }
    if (model.requiresNetwork || model.runtime == RuntimeKind.remote) {
      throw const RuntimeException('Remote models cannot be loaded locally.');
    }
    if (model.runtime != kind) {
      throw RuntimeException('Model runtime mismatch: ${model.runtime.name}.');
    }
  }
}
