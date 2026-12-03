import 'package:flutter_test/flutter_test.dart';
import 'package:aurora_mobile/app/aurora_app.dart';
void main() {
  testWidgets('shows AURORA navigation shell', (tester) async {
    await tester.pumpWidget(const AuroraApp());
    expect(find.text('AURORA'), findsOneWidget);
    expect(find.text('Tasks'), findsOneWidget);
    expect(find.text('Memory'), findsOneWidget);
  });
}
