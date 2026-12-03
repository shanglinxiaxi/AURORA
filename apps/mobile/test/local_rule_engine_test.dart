import 'package:flutter_test/flutter_test.dart';
import 'package:aurora_mobile/core/logic/local_rule_engine.dart';
void main() {
  const engine = LocalRuleEngine();
  test('recognizes task prefix', () => expect(engine.classify('任务:检查样品'), IntentKind.createTask));
  test('recognizes memory prefix', () => expect(engine.classify('remember: local first'), IntentKind.saveMemory));
  test('unknown text remains unknown', () => expect(engine.classify('hello'), IntentKind.unknown));
}
