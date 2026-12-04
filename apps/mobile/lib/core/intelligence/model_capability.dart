enum ModelModality { text, vision, audio, multimodal }

enum RuntimeKind { execuTorch, liteRtLm, llamaCpp, mlcLlm, remote }

class ModelCapability {
  const ModelCapability({
    required this.id,
    required this.runtime,
    required this.modalities,
    required this.estimatedMemoryMb,
    required this.estimatedLatencyMs,
    required this.qualityScore,
    required this.energyScore,
    required this.licenseId,
    required this.licenseVerified,
    this.modelPath,
    this.requiresNetwork = false,
  });

  final String id;
  final RuntimeKind runtime;
  final Set<ModelModality> modalities;
  final int estimatedMemoryMb;
  final int estimatedLatencyMs;
  final double qualityScore;
  final double energyScore;
  final String licenseId;
  final bool licenseVerified;
  final String? modelPath;
  final bool requiresNetwork;
}

class DeviceProfile {
  const DeviceProfile({
    required this.availableMemoryMb,
    required this.maxLatencyMs,
    required this.networkAvailable,
  });

  final int availableMemoryMb;
  final int maxLatencyMs;
  final bool networkAvailable;
}

class IntelligenceRequest {
  const IntelligenceRequest({
    required this.modality,
    required this.memoryBudgetMb,
    required this.latencyBudgetMs,
    this.allowNetwork = false,
    this.requireVerifiedLicense = true,
  });

  final ModelModality modality;
  final int memoryBudgetMb;
  final int latencyBudgetMs;
  final bool allowNetwork;
  final bool requireVerifiedLicense;
}
