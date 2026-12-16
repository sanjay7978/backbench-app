import 'package:backbench/app/app.dart';
import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/core/db/db_provider.dart';
import 'package:backbench/features/timetable/ui/paste_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('with no timetable the app lands on the paste screen', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [dbProvider.overrideWithValue(db)],
        child: const App(),
      ),
    );
    // Widget tests run in a fake-async zone; runAsync lets real DB I/O finish.
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(PasteScreen), findsOneWidget);
    // Unmount, and let drift's stream-cancel timer fire before closing the DB.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  }, timeout: const Timeout(Duration(seconds: 30)));
}
