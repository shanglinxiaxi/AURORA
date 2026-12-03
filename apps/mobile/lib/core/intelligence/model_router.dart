import 'model_capability.dart';

class ModelRouter {
  const ModelRouter();

  ModelCapability? select({
    required List<ModelCapability> candidates,
    required DeviceProfile device,
    required IntelligenceRequest request,
  }) {
    final eligible = candidates.where((model) {
      final memoryLimit = request.memoryBudgetMb < device.availableMemoryMb
          ? request.memoryBudgetMb
          : device.availableMemoryMb;
      final latencyLimit = request.latencyBudgetMs < device.maxLatencyMs
          ? request.latencyBudgetMs
          : device.maxLatencyMs;

      if (!model.modalities.contains(request.modality)) return false;
      if (model.estimatedMemoryMb > memoryLimit) return false;
      if (model.estimatedLatencyMs > latencyLimit) return false;
      if (model.requiresNetwork &&
          (!request.allowNetwork || !device.networkAvailable)) {
        return false;
      }
      if (request.requireVerifiedLicense && !model.licenseVerified) {
        return false;
      }
      return true;
    }).toList();

    if (eligible.isEmpty) return null;

    eligible.sort((a, b) {
      final scoreDifference = _utility(b, request) - _utility(a, request);
      if (scoreDifference.abs() > 0.000001) {
        return scoreDifference > 0 ? 1 : -1;
      }
      return a.id.compareTo(b.id);
    });
    return eligible.first;
  }

  double _utility(ModelCapability model, IntelligenceRequest request) {
    final memoryRatio = model.estimatedMemoryMb / request.memoryBudgetMb;
    final latencyRatio = model.estimatedLatencyMs / request.latencyBudgetMs;
    final quality = model.qualityScore.clamp(0, 5) / 5;
    final energy = model.energyScore.clamp(0, 5) / 5;
    final memoryEfficiency = 1 - memoryRatio.clamp(0, 1);
    final latencyEfficiency = 1 - latencyRatio.clamp(0, 1);

    return quality * 0.50 +
        latencyEfficiency * 0.20 +
        memoryEfficiency * 0.20 +
        energy * 0.10;
  }
}
