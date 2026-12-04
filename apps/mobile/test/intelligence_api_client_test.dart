import 'package:flutter_test/flutter_test.dart';
import 'package:aurora_mobile/core/intelligence/intelligence_api_client.dart';

void main() {
  test('API remains disabled when no base URL is configured', () async {
    final client = IntelligenceApiClient(baseUrl: '');
    expect(client.isConfigured, isFalse);
    expect(
      () => client.execute(text: 'hello'),
      throwsA(isA<IntelligenceApiException>()),
    );
    client.close();
  });

  test('parses execution result and provenance', () {
    final result = IntelligenceApiResult.fromJson({
      'status': 'completed',
      'result': {
        'text': '已完成',
        'runtime': 'deterministic-baseline',
      },
      'provenance': {
        'network_used': false,
        'memory_read': true,
        'memory_written': false,
      },
    });

    expect(result.status, 'completed');
    expect(result.text, '已完成');
    expect(result.runtime, 'deterministic-baseline');
    expect(result.networkUsed, isFalse);
    expect(result.memoryRead, isTrue);
    expect(result.memoryWritten, isFalse);
  });

  test('uses safe defaults for incomplete server response', () {
    final result = IntelligenceApiResult.fromJson({});
    expect(result.status, 'unknown');
    expect(result.text, isEmpty);
    expect(result.networkUsed, isFalse);
    expect(result.memoryRead, isFalse);
    expect(result.memoryWritten, isFalse);
  });
}
