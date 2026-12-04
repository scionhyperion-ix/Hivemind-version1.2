import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:multiplicity/database/database.dart';
import 'package:multiplicity/main.dart' as app;
import 'package:multiplicity/services/accessibility_service.dart';
import 'package:multiplicity/services/data_maintenance.dart';
import 'package:multiplicity/views/edit_front_sheet.dart';
import 'package:multiplicity/views/fronting.dart';
import 'package:multiplicity/views/fronting_section.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late FrontEntry original;
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'custom_front_statuses': ['Resting'],
    });
    DataMaintenance.instance.working = false;
    DataMaintenance.instance.needsRecovery = false;
    DataMaintenance.instance.notice = null;
    await AccessibilityService.instance.init();
    app.db = AppDatabase.forTesting(NativeDatabase.memory());
    await app.db.customStatement(
      "INSERT INTO alters (alter_id, system_id, name) VALUES (1, 1, 'Alex'), (2, 1, 'Robin')",
    );
    await app.db.customStatement(
      "INSERT INTO front_entries (system_id, alter_id, start_time, status, notes) VALUES (1, 1, 1000, 'co-front', 'Keep this note')",
    );
    original = (await app.db.select(app.db.frontEntries).get()).single;
  });
  tearDown(() async {
    await app.db.close();
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pumpAndSettle();
    }
  }

  Future<void> open(
    WidgetTester tester, {
    bool switching = false,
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
          home: Scaffold(
            body: Builder(
              builder: (context) => FilledButton(
                onPressed: () {
                  if (switching) {
                    showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => const FrontSwitchModal(),
                    );
                  } else {
                    showEditFrontSheet(context, original);
                  }
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await settle(tester);
  }

  Finder activeScrollable() => find
      .descendant(
        of: find.byType(EditFrontSheet).evaluate().isNotEmpty
            ? find.byType(EditFrontSheet)
            : find.byType(FrontSwitchModal),
        matching: find.byType(Scrollable),
      )
      .first;

  Future<void> press(WidgetTester tester, String label) async {
    await tester.scrollUntilVisible(
      find.text(label),
      180,
      scrollable: activeScrollable(),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(label));
    await settle(tester);
  }

  testWidgets('switch start picker supports choosing and resetting a time', (
    tester,
  ) async {
    await open(tester, switching: true);
    await tester.tap(find.text('New fronts start'));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.byType(TimePickerDialog), findsOneWidget);
    await tester.tap(find.text('OK'));
    await settle(tester);
    expect(find.byTooltip('Use current time'), findsOneWidget);
    await tester.tap(find.byTooltip('Use current time'));
    await tester.pumpAndSettle();
    expect(find.text('Now'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets(
    'editor saves status and notes without starting another session',
    (tester) async {
      await open(tester);
      expect(find.text('Resting'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('front-status')),
        'Resting',
      );
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('front-notes')),
        180,
        scrollable: activeScrollable(),
      );
      await tester.enterText(
        find.byKey(const ValueKey('front-notes')),
        'Updated',
      );
      await press(tester, 'Save changes');
      expect(find.text('Edit ongoing front'), findsNothing);
      final rows = await tester.runAsync(
        () => app.db.select(app.db.frontEntries).get(),
      );
      expect(rows!.single.entryId, original.entryId);
      expect(rows.single.startTime, original.startTime);
      expect(rows.single.status, 'Resting');
      expect(rows.single.notes, 'Updated');
      expect(rows.single.mood, null);
      expect(rows.single.endTime, null);
    },
  );

  testWidgets(
    'cancel discards edits and save stays reachable with large text and keyboard',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await open(tester, scale: 1.5);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('front-notes')),
        180,
        scrollable: activeScrollable(),
      );
      await tester.enterText(
        find.byKey(const ValueKey('front-notes')),
        'Discard me',
      );
      tester.view.viewInsets = const FakeViewPadding(bottom: 220);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Save changes'),
        180,
        scrollable: activeScrollable(),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), null);
      await press(tester, 'Cancel');
      final rows = await tester.runAsync(
        () => app.db.select(app.db.frontEntries).get(),
      );
      expect(rows, [original]);
    },
  );

  testWidgets('stale save explains the conflict and keeps editor open', (
    tester,
  ) async {
    await open(tester);
    await tester.runAsync(
      () => app.db.customStatement(
        "UPDATE front_entries SET notes = 'Changed elsewhere'",
      ),
    );
    await press(tester, 'Save changes');
    expect(find.textContaining('changed or ended'), findsOneWidget);
    expect(find.byType(EditFrontSheet), findsOneWidget);
    await press(tester, 'Cancel');
    final rows = await tester.runAsync(
      () => app.db.select(app.db.frontEntries).get(),
    );
    expect(rows!.single.notes, 'Changed elsewhere');
  });

  testWidgets(
    'Switch Front preselects current members and preserves their details',
    (tester) async {
      await open(tester, switching: true);
      expect(find.text('1 selected'), findsOneWidget);
      await press(tester, 'Save front');
      final rows = await tester.runAsync(
        () => app.db.select(app.db.frontEntries).get(),
      );
      expect(rows!.length, 1);
      expect(rows.single.entryId, original.entryId);
      expect(rows.single.startTime, original.startTime);
      expect(rows.single.status, original.status);
      expect(rows.single.notes, original.notes);
      expect(rows.single.mood, original.mood);
    },
  );
  testWidgets('member status labels remain editable on a narrow screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await open(tester, switching: true, scale: 1.5);
    await tester.ensureVisible(find.byTooltip('Set member statuses'));
    await tester.tap(find.byTooltip('Set member statuses'));
    await settle(tester);
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      'Resting; Quiet; resting',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await settle(tester);
    expect(find.text('Resting; Quiet'), findsOneWidget);
    expect(tester.takeException(), null);
    await press(tester, 'Save front');
    final rows = await tester.runAsync(
      () => app.db.select(app.db.frontEntries).get(),
    );
    expect(rows!.single.status, 'Resting; Quiet');
    expect(rows.single.startTime, original.startTime);
  });

  testWidgets(
    'member correction can be searched and updates the existing session',
    (tester) async {
      await open(tester);
      await tester.tap(find.text('Member'));
      await settle(tester);
      await tester.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextField),
        ),
        'Robin',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, 'Robin'));
      await settle(tester);
      expect(
        find.textContaining('corrects the member for the whole session'),
        findsOneWidget,
      );
      await press(tester, 'Save changes');
      final rows = await tester.runAsync(
        () => app.db.select(app.db.frontEntries).get(),
      );
      expect(rows!.single.alterId, 2);
      expect(rows.single.entryId, original.entryId);
      expect(rows.single.startTime, original.startTime);
    },
  );

  testWidgets(
    'ending every current front requires confirmation and cancellation preserves data',
    (tester) async {
      await open(tester, switching: true);
      await tester.tap(find.text('Alex'));
      await tester.pumpAndSettle();
      await press(tester, 'Save front');
      expect(find.text('End all current fronts?'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
      await settle(tester);
      expect(
        await tester.runAsync(() => app.db.select(app.db.frontEntries).get()),
        [original],
      );
      await press(tester, 'Save front');
      await tester.tap(find.widgetWithText(FilledButton, 'End all fronts'));
      await settle(tester);
      final rows = await tester.runAsync(
        () => app.db.select(app.db.frontEntries).get(),
      );
      expect(rows!.single.entryId, original.entryId);
      expect(rows.single.startTime, original.startTime);
      expect(rows.single.endTime, isNotNull);
    },
  );
  testWidgets(
    'edited front cards keep their edit controls accessible with long details',
    (tester) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.runAsync(
        () => app.db.customStatement(
          "UPDATE front_entries SET is_main_fronter = 1, status = 'A longer custom fronting status', notes = 'A longer note about the current front', mood = 3, energy = 4",
        ),
      );
      final entries = await tester.runAsync(
        () => app.db.select(app.db.frontEntries).get(),
      );
      final members = await tester.runAsync(
        () => app.db.select(app.db.alters).get(),
      );
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: AccessibilityService.instance,
          child: MaterialApp(
            home: MediaQuery(
              data: const MediaQueryData(
                size: Size(320, 800),
                textScaler: TextScaler.linear(1.5),
              ),
              child: Scaffold(
                body: SingleChildScrollView(
                  child: FrontingSection(
                    entries: entries!,
                    alters: {for (final m in members!) m.alterId: m},
                    onEndFront: (_) async {},
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), null);
      expect(find.byTooltip('Edit ongoing front'), findsOneWidget);
      await tester.tap(find.byTooltip('Edit ongoing front'));
      await settle(tester);
      expect(find.byType(EditFrontSheet), findsOneWidget);
      await press(tester, 'Cancel');
    },
  );
}
