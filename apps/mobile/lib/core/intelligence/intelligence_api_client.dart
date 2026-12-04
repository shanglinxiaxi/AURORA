import 'dart:convert';
import 'dart:io';

/// Explicitly configured API client. An empty base URL disables networking.
class IntelligenceApiClient {
  IntelligenceApiClient({
    String? baseUrl,
    HttpClient? httpClient,
  })  : baseUrl = (baseUrl ?? const String.fromEnvironment('AURORA_API_BASE_URL'))
            .trim(),
        _httpClient = httpClient ?? HttpClient();

  final String baseUrl;
  final HttpClient _httpClient;

  bool get isConfigured => baseUrl.isNotEmpty;

  Future<IntelligenceApiResult> execute({
    required String text,
    bool includeMemoryContext = false,
    int memoryLimit = 5,
    bool allowNetwork = false,
    bool allowCloud = false,
  }) async {
    if (!isConfigured) {
      throw const IntelligenceApiException(
        'API 未配置。默认不会连接网络，请在构建时显式配置服务地址。',
      );
    }
    if (text.trim().isEmpty) {
      throw const IntelligenceApiException('请输入内容。');
    }
    if (memoryLimit < 1 || memoryLimit > 10) {
      throw const IntelligenceApiException('记忆检索数量必须在 1–10 之间。');
    }

    final root = Uri.tryParse(baseUrl);
    if (root == null || !root.hasScheme || root.host.isEmpty) {
      throw const IntelligenceApiException('服务地址格式无效。');
    }
    final endpoint = root.replace(
      path: '${root.path.replaceFirst(RegExp(r'/+$'), '')}/api/v1/intelligence/execute',
      query: null,
      fragment: null,
    );

    final request = await _httpClient.postUrl(endpoint).timeout(
      const Duration(seconds: 15),
    );
    request.headers.contentType = ContentType.json;
    request.headers.set(HttpHeaders.acceptHeader, ContentType.json.mimeType);
    request.write(jsonEncode({
      'text': text.trim(),
      'locale': 'zh-CN',
      'allow_network': allowNetwork,
      'allow_cloud': allowCloud,
      'include_memory_context': includeMemoryContext,
      'memory_limit': memoryLimit,
    }));

    final response = await request.close().timeout(
      const Duration(seconds: 30),
    );
    final body = await response.transform(utf8.decoder).join();
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw IntelligenceApiException(
        '服务返回错误（HTTP ${response.statusCode}）：${body.isEmpty ? '无详细信息' : body}',
      );
    }
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) {
      throw const IntelligenceApiException('服务响应格式无效。');
    }
    return IntelligenceApiResult.fromJson(decoded);
  }

  void close() => _httpClient.close(force: true);
}

class IntelligenceApiResult {
  const IntelligenceApiResult({
    required this.status,
    required this.text,
    required this.runtime,
    required this.networkUsed,
    required this.memoryRead,
    required this.memoryWritten,
  });

  factory IntelligenceApiResult.fromJson(Map<String, dynamic> json) {
    final result = json['result'] as Map<String, dynamic>? ?? {};
    final provenance = json['provenance'] as Map<String, dynamic>? ?? {};
    return IntelligenceApiResult(
      status: json['status'] as String? ?? 'unknown',
      text: result['text'] as String? ?? '',
      runtime: result['runtime'] as String?,
      networkUsed: provenance['network_used'] as bool? ?? false,
      memoryRead: provenance['memory_read'] as bool? ?? false,
      memoryWritten: provenance['memory_written'] as bool? ?? false,
    );
  }

  final String status;
  final String text;
  final String? runtime;
  final bool networkUsed;
  final bool memoryRead;
  final bool memoryWritten;
}

class IntelligenceApiException implements Exception {
  const IntelligenceApiException(this.message);
  final String message;

  @override
  String toString() => message;
}
