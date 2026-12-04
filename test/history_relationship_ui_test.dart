import 'package:drift/drift.dart' show driftRuntimeOptions, Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:multiplicity/database/database.dart';
import 'package:multiplicity/main.dart' as app;
import 'package:multiplicity/services/accessibility_service.dart';
import 'package:multiplicity/views/edit_front_sheet.dart';
import 'package:multiplicity/views/direct_relationships.dart';
import 'package:multiplicity/views/front_timeline.dart';
import 'package:multiplicity/views/front_change_history.dart';
import 'package:multiplicity/views/member_front_history.dart';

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

  testWidgets(
    'manual front creation chooses a member and saves a completed session',
    (tester) async {
      await mount(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showPastFrontSheet(context),
              child: const Text('Open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await settle(tester);
      await tester.tap(find.text('Choose a member'));
      await settle(tester);
      await tester.enterText(
        find.widgetWithText(TextField, 'Search members'),
        'Robin',
      );
      await tester.tap(find.widgetWithText(ListTile, 'Robin'));
      await settle(tester);
      final save = find.widgetWithText(FilledButton, 'Add past front');
      await tester.scrollUntilVisible(
        save,
        180,
        scrollable: find
            .descendant(
              of: find.byType(EditFrontSheet),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.tap(save);
      await settle(tester);
      expect(find.byType(EditFrontSheet), findsNothing);
      final entry = (await app.db.select(app.db.frontEntries).get()).single;
      expect(entry.alterId, 2);
      expect(entry.endTime, isNotNull);
      await finish(tester);
    },
  );

  testWidgets('direct relationship creation preserves one-way direction', (
    tester,
  ) async {
    await mount(tester, const DirectRelationshipsPage(memberId: 1));
    await tester.tap(find.byTooltip('Add relationship'));
    await settle(tester);
    await tester.tap(find.text('Choose member'));
    await settle(tester);
    await tester.tap(find.text('Robin').first);
    await settle(tester);
    await tester.tap(find.byType(SwitchListTile));
    await tester.enterText(
      find.widgetWithText(TextField, 'Relationship label'),
      'protects',
    );
    final save = find.widgetWithText(FilledButton, 'Save relationship');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await settle(tester);
    final entry =
        (await app.db.select(app.db.directRelationships).get()).single;
    expect(entry.fromAlterId, 1);
    expect(entry.toAlterId, 2);
    expect(entry.mutual, isFalse);
    expect(find.text('Alex'), findsOneWidget);
    expect(find.text('Robin'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_forward), findsOneWidget);
    await finish(tester);
  });

  testWidgets(
    'timeline shows overlapping sessions on a narrow screen with large text',
    (tester) async {
      tester.view.physicalSize = const Size(320, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      await app.db.customStatement(
        "INSERT INTO front_entries (system_id, alter_id, start_time, end_time) VALUES (1, 1, ${now - 3600}, $now), (1, 2, ${now - 1800}, $now)",
      );
      await mount(tester, const FrontTimeline(), scale: 1.5);
      expect(find.text('Alex'), findsOneWidget);
      expect(find.text('Robin'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Alex'));
      await settle(tester);
      expect(find.text('Edit past front'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await finish(tester);
    },
  );
  testWidgets('timeline stays usable in a short landscape window', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(600, 280);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await mount(tester, const FrontTimeline(), scale: 2);
    expect(tester.takeException(), isNull);
    await finish(tester);
  });

  testWidgets('open relationship list refreshes after a member is deleted', (
    tester,
  ) async {
    await app.db.customStatement(
      "INSERT INTO direct_relationships (system_id, from_alter_id, to_alter_id, label, mutual) VALUES (1, 1, 2, 'friend', 1)",
    );
    await mount(tester, const DirectRelationshipsPage());
    expect(find.text('Alex'), findsOneWidget);
    await (app.db.delete(
      app.db.alters,
    )..where((a) => a.alterId.equals(2))).go();
    await settle(tester);
    expect(find.text('Alex'), findsNothing);
    expect(
      find.text('No direct relationships yet. Tap + to connect two members.'),
      findsOneWidget,
    );
    await finish(tester);
  });
  testWidgets('session changes display previous values and refresh live', (
    tester,
  ) async {
    await app.db.customStatement(
      "INSERT INTO front_entries (entry_id, system_id, alter_id, start_time, status, mood) VALUES (1, 1, 1, 1000, 'Resting', 2)",
    );
    await mount(tester, const FrontChangeHistoryPage(entryId: 1));
    expect(find.text('Session recorded'), findsOneWidget);
    await (app.db.update(
      app.db.frontEntries,
    )..where((f) => f.entryId.equals(1))).write(
      const FrontEntriesCompanion(status: Value('Co-front'), mood: Value(4)),
    );
    await settle(tester);
    expect(find.text('Status: Resting to Co-front'), findsOneWidget);
    expect(find.text('Mood: 2 to 4'), findsOneWidget);
    await finish(tester);
  });

  testWidgets(
    'member history includes ongoing and completed sessions only for that member',
    (tester) async {
      await app.db.customStatement(
        "INSERT INTO front_entries (system_id, alter_id, start_time, end_time, status) VALUES (1, 1, 1000, 2000, 'Own past'), (1, 1, 3000, NULL, 'Own current'), (1, 2, 1000, 2000, 'Other member')",
      );
      final member = (await app.db.select(app.db.alters).get()).first;
      await mount(tester, MemberFrontHistoryPage(member: member));
      expect(find.text('Ongoing front'), findsOneWidget);
      expect(find.text('Status: Own current'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Status: Own past'), 250);
      expect(find.text('Status: Own past'), findsOneWidget);
      expect(find.text('Status: Other member'), findsNothing);
      await tester.tap(find.text('Add past front'));
      await settle(tester);
      expect(
        find.descendant(
          of: find.byType(EditFrontSheet),
          matching: find.text('Alex'),
        ),
        findsOneWidget,
      );
      await finish(tester);
    },
  );

  testWidgets('member history can load more than fifty sessions', (
    tester,
  ) async {
    for (var i = 0; i < 55; i++) {
      await app.db.customStatement(
        "INSERT INTO front_entries (system_id, alter_id, start_time, end_time, status) VALUES (1, 1, ?, ?, ?)",
        [1000 + i * 100, 1050 + i * 100, 'Session $i'],
      );
    }
    final member = (await app.db.select(app.db.alters).get()).first;
    await mount(tester, MemberFrontHistoryPage(member: member));
    await tester.scrollUntilVisible(
      find.text('Load older entries'),
      800,
      maxScrolls: 100,
    );
    await tester.tap(find.text('Load older entries'));
    await settle(tester);
    await tester.scrollUntilVisible(find.text('Status: Session 0'), 500);
    expect(find.text('Status: Session 0'), findsOneWidget);
    await finish(tester);
  });
}
