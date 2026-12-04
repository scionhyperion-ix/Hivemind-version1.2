import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:multiplicity/database/database.dart';
import 'package:multiplicity/main.dart' as app;
import 'package:multiplicity/services/accessibility_service.dart';
import 'package:multiplicity/widgets/system_status_card.dart';
import 'package:multiplicity/services/system_status_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AccessibilityService.instance.init();
    app.db = AppDatabase.forTesting(NativeDatabase.memory());
    await app.db.customStatement(
      "INSERT INTO alters (alter_id, system_id, name) VALUES (1, 1, 'Alex'), (2, 1, 'Robin')",
    );
  });
  tearDown(() => app.db.close());
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pumpAndSettle();
    }
  }

  Future<void> mount(
    WidgetTester tester,
    Widget home, {
    double scale = 1,
  }) async {
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: AccessibilityService.instance,
        child: MaterialApp(
          theme: ThemeData(
            colorScheme: AccessibilityService.instance.colorScheme,
          ),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: home,
        ),
      ),
    );
    await settle(tester);
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 1));
  }

  testWidgets('status can be saved and cleared without any front sessions', (
    tester,
  ) async {
    await mount(tester, const Scaffold(body: SystemStatusCard()));
    await tester.tap(find.text('System Status'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Resting');
    await tester.tap(find.text('Save'));
    await settle(tester);
    expect(find.text('Resting'), findsOneWidget);
    expect(await app.db.select(app.db.frontEntries).get(), isEmpty);
    expect(
      (await app.db.select(app.db.systemTable).get()).single.status,
      'Resting',
    );
    await tester.tap(find.text('System Status'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear status'));
    await settle(tester);
    expect(find.text('No system status set'), findsOneWidget);
    expect(
      (await app.db.select(app.db.systemTable).get()).single.status,
      isNull,
    );
    await finish(tester);
  });

  test('stale status edits do not overwrite newer changes', () async {
    final service = SystemStatusService(app.db);
    await service.save(systemId: 1, expected: null, value: ' Resting ');
    await expectLater(
      service.save(systemId: 1, expected: null, value: 'Busy'),
      throwsFormatException,
    );
    expect(
      (await app.db.select(app.db.systemTable).get()).single.status,
      'Resting',
    );
  });
}
