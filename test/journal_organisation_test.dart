import 'package:drift/drift.dart' show driftRuntimeOptions, Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:multiplicity/database/database.dart';
import 'package:multiplicity/main.dart' as app;
import 'package:multiplicity/services/accessibility_service.dart';
import 'package:multiplicity/views/journal.dart';
import 'package:multiplicity/views/subsystems.dart'
    show deleteSubsystemRecursive;
import 'package:multiplicity/services/encryption.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:typed_data';
import 'package:multiplicity/widgets/delete_action_card.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await EncryptionService.instance.init();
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

  testWidgets('journals filter by author, pin entries and confirm deletion', (
    tester,
  ) async {
    for (var id = 1; id <= 2; id++) {
      await app.db
          .into(app.db.journalEntries)
          .insert(
            JournalEntriesCompanion.insert(
              systemId: 1,
              alterId: Value(id),
              title: Value('Entry $id'),
              content: EncryptionService.instance.encrypt(
                Uint8List.fromList([65]),
              ),
              createdAt: Value(DateTime(2026, 1, id)),
            ),
          );
    }
    await mount(tester, const JournalPage(memberId: 1));
    expect(find.text('Entry 1'), findsOneWidget);
    expect(find.text('Entry 2'), findsNothing);
    expect(find.byType(Dismissible), findsNothing);
    await tester.tap(find.byTooltip('Pin entry'));
    await settle(tester);
    expect(
      (await app.db.select(app.db.journalEntries).get()).where(
        (j) => j.isPinned,
      ),
      hasLength(1),
    );
    await tester.tap(find.text('All authors'));
    await settle(tester);
    expect(
      tester.getTopLeft(find.text('Entry 1')).dy,
      lessThan(tester.getTopLeft(find.text('Entry 2')).dy),
    );
    await tester.tap(find.text('Filter by author'));
    await settle(tester);
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      'Robin',
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(ListTile, 'Robin'),
      ),
    );
    await settle(tester);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.widgetWithText(TextButton, 'Robin'), findsOneWidget);
    expect(find.text('Entry 1'), findsNothing);
    expect(find.text('Entry 2'), findsOneWidget);
    await tester.tap(find.byTooltip('Delete item'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await settle(tester);
    expect(await app.db.select(app.db.journalEntries).get(), hasLength(2));
    await finish(tester);
  });

  testWidgets(
    'profile journal creation retains archived author and retries failed saves',
    (tester) async {
      await app.db.customStatement(
        "UPDATE alters SET is_archived = 1 WHERE alter_id = 2",
      );
      await mount(tester, const JournalEntryPage(initialAuthorId: 2));
      expect(tester.takeException(), null);
      expect(find.text('Robin : tap to change'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, 'Keep my draft');
      await app.db.customStatement(
        "CREATE TRIGGER reject_journal BEFORE INSERT ON journal_entries BEGIN SELECT RAISE(ABORT, 'test failure'); END",
      );
      await tester.tap(find.widgetWithText(TextButton, 'Save'));
      await settle(tester);
      expect(find.text('Keep my draft'), findsOneWidget);
      expect(find.text('Save'), findsOneWidget);
      expect(await app.db.select(app.db.journalEntries).get(), isEmpty);
      await app.db.customStatement('DROP TRIGGER reject_journal');
      await tester.tap(find.widgetWithText(TextButton, 'Save'));
      await settle(tester);
      final entries = await app.db.select(app.db.journalEntries).get();
      expect(entries.single.alterId, 2);
      expect(entries.single.isSystemJournal, false);
      expect(entries.single.title, 'Keep my draft');
      await finish(tester);
    },
  );

  testWidgets('journal editor deletion is confirmed and succeeds', (
    tester,
  ) async {
    await app.db
        .into(app.db.journalEntries)
        .insert(
          JournalEntriesCompanion.insert(
            systemId: 1,
            content: EncryptionService.instance.encrypt(
              Uint8List.fromList([65]),
            ),
          ),
        );
    final entry = (await app.db.select(app.db.journalEntries).get()).single;
    await mount(tester, JournalEntryPage(entry: entry));
    await tester.tap(find.byTooltip('Delete entry'));
    await settle(tester);
    expect(tester.takeException(), null);
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await settle(tester);
    expect(await app.db.select(app.db.journalEntries).get(), isEmpty);
    await finish(tester);
  });

  test('nested subsystem deletion rolls back on parent failure', () async {
    await app.db.customStatement(
      "INSERT INTO subsystems (subsystem_id, system_id, name) VALUES (1, 1, 'Parent')",
    );
    await app.db.customStatement(
      "INSERT INTO subsystems (subsystem_id, system_id, name, parent_subsystem_id) VALUES (2, 1, 'Child', 1)",
    );
    await app.db.customStatement(
      "CREATE TRIGGER reject_subsystem BEFORE DELETE ON subsystems WHEN OLD.subsystem_id = 1 BEGIN SELECT RAISE(ABORT, 'test failure'); END",
    );
    await expectLater(deleteSubsystemRecursive(1), throwsA(anything));
    expect(await app.db.select(app.db.subsystems).get(), hasLength(2));
    await app.db.customStatement('DROP TRIGGER reject_subsystem');
    await deleteSubsystemRecursive(1);
    expect(await app.db.select(app.db.subsystems).get(), isEmpty);
  });

  testWidgets('explicit deletion ignores swipe and waits for confirmation', (
    tester,
  ) async {
    var count = 0;
    await mount(
      tester,
      Scaffold(
        body: DeleteActionCard(
          onDelete: () => count++,
          child: const SizedBox(height: 100, child: Text('Note')),
        ),
      ),
    );
    await tester.drag(find.text('Note'), const Offset(-200, 0));
    await tester.pumpAndSettle();
    expect(count, 0);
    await tester.tap(find.byTooltip('Delete item'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(count, 1);
    await finish(tester);
  });
}
