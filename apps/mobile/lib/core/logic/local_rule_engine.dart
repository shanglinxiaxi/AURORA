enum IntentKind { createTask, saveMemory, explain, unknown }

class LocalRuleEngine {
  const LocalRuleEngine();
  IntentKind classify(String input) {
    final text = input.trim().toLowerCase();
    if (text.isEmpty) return IntentKind.unknown;
    if (text.startsWith('task:') || text.startsWith('任务:')) return IntentKind.createTask;
    if (text.startsWith('remember:') || text.startsWith('记住:')) return IntentKind.saveMemory;
    if (text.startsWith('why ') || text.startsWith('explain ') || text.startsWith('解释')) {
      return IntentKind.explain;
    }
    return IntentKind.unknown;
  }
}
