import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:aurora_mobile/app/aurora_app.dart';
import 'package:aurora_mobile/core/storage/local_database.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  tearDownAll(() async {
    await LocalDatabase.instance.close();
  });

  testWidgets('shows AURORA navigation shell', (tester) async {
    await tester.pumpWidget(const AuroraApp());
    // The empty task ListView has an ongoing scroll activity; pump a bounded
    // frame instead of waiting for every ticker to settle.
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('AURORA'), findsOneWidget);
    expect(find.text('Tasks'), findsOneWidget);
    expect(find.text('Memory'), findsOneWidget);
  });
}
