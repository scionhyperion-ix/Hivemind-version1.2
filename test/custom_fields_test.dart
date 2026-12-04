import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:multiplicity/database/database.dart';
import 'package:multiplicity/main.dart' as app;
import 'package:multiplicity/services/accessibility_service.dart';
import 'package:multiplicity/views/alter_profile.dart';
import 'package:multiplicity/views/members.dart';
import 'package:multiplicity/views/alter_templates.dart';
import 'package:multiplicity/views/global_field_order_page.dart';
import 'package:multiplicity/services/custom_field_service.dart';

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

  test(
    'templates retain values, privacy and order without duplicating globals',
    () async {
      await app.db.customStatement(
        "INSERT INTO custom_fields (alter_id, field_name, field_value, field_type, is_private, sort_order) VALUES (0, 'Role', NULL, 'text', 0, 1), (1, 'Role', 'Host', 'text', 1, 2), (1, 'Birthday', '12/03/2000', 'date', 0, 1)",
      );
      final member = (await app.db.select(app.db.alters).get()).first;
      final template = await saveTemplateFromAlter(
        alter: member,
        templateName: 'Example',
        role: null,
      );
      await CustomFieldService(
        app.db,
      ).createMemberFields(2, parseTemplateFields(template));
      final fields = await (app.db.select(
        app.db.customFields,
      )..where((f) => f.alterId.equals(2))).get();
      expect(fields, hasLength(2));
      expect(fields.first.fieldName, 'Birthday');
      expect(fields.first.fieldValue, '12/03/2000');
      expect(fields.last.fieldValue, 'Host');
      expect(fields.last.isPrivate, isTrue);
      expect(fields.last.sortOrder, 2);
    },
  );

  test('old templates and global reordering preserve member values', () async {
    final service = CustomFieldService(app.db);
    await service.saveGlobal(name: 'First', type: 'text');
    await service.saveGlobal(name: 'Second', type: 'number');
    final before = await service.globals();
    await service.reorderGlobals(
      before,
      before.reversed.map((f) => f.fieldId).toList(),
    );
    expect((await service.globals()).first.fieldName, 'Second');
    await expectLater(
      service.reorderGlobals(before, before.map((f) => f.fieldId).toList()),
      throwsFormatException,
    );
    await app.db.customStatement(
      'DELETE FROM custom_fields WHERE alter_id = 2',
    );
    await service.createMemberFields(2, [
      {'fieldName': 'Legacy', 'fieldType': 'text', 'isPrivate': true},
    ]);
    final fields = await (app.db.select(
      app.db.customFields,
    )..where((f) => f.alterId.equals(2))).get();
    expect(fields, hasLength(3));
    expect(fields.first.fieldValue, isNull);
    expect(fields.first.sortOrder, 1);
    expect(fields.first.isPrivate, isTrue);
  });

  test(
    'global rename retains private values and duplicate names are rejected',
    () async {
      final service = CustomFieldService(app.db);
      await service.saveGlobal(name: 'Role', type: 'text');
      await app.db.customStatement(
        "UPDATE custom_fields SET field_value = 'Secret', is_private = 1 WHERE alter_id = 1",
      );
      final global = (await service.globals()).single;
      await service.saveGlobal(expected: global, name: 'Roles', type: 'text');
      final member = (await (app.db.select(
        app.db.customFields,
      )..where((f) => f.alterId.equals(1))).get()).single;
      expect(member.fieldValue, 'Secret');
      expect(member.isPrivate, isTrue);
      await expectLater(
        service.saveGlobal(name: 'ROLES', type: 'text'),
        throwsFormatException,
      );
    },
  );

  testWidgets('global order controls persist their changes', (tester) async {
    final service = CustomFieldService(app.db);
    await service.saveGlobal(name: 'First', type: 'text');
    await service.saveGlobal(name: 'Second', type: 'text');
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await mount(tester, const GlobalFieldOrderPage(), scale: 1.5);
    await tester.tap(find.byTooltip('Move Second up'));
    await settle(tester);
    expect((await service.globals()).first.fieldName, 'Second');
    expect(tester.takeException(), isNull);
    await finish(tester);
  });

  testWidgets(
    'profile editing preserves scroll and deletion needs confirmation',
    (tester) async {
      for (var i = 1; i <= 24; i++) {
        await app.db.customStatement(
          "INSERT INTO custom_fields (alter_id, field_name, field_value, sort_order) VALUES (1, ?, 'Value', ?)",
          ['Field $i', i],
        );
      }
      final member = (await app.db.select(app.db.alters).get()).first;
      await mount(tester, AlterProfilePage(alter: member));
      await tester.tap(find.text('DETAILS').first);
      await settle(tester);
      final scroll = find
          .descendant(
            of: find.byKey(const PageStorageKey('member-details-1')),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        find.byTooltip('Edit Field 18'),
        400,
        scrollable: scroll,
      );
      final before = tester.state<ScrollableState>(scroll).position.pixels;
      await tester.tap(find.byTooltip('Edit Field 18'));
      await settle(tester);
      await tester.enterText(find.byType(TextField).last, 'Updated');
      await tester.tap(find.text('Save'));
      await settle(tester);
      expect(
        tester.state<ScrollableState>(scroll).position.pixels,
        closeTo(before, 2),
      );
      expect(find.text('Updated'), findsOneWidget);
      await tester.tap(find.byTooltip('Remove Field 18'));
      await settle(tester);
      await tester.tap(find.text('Cancel'));
      await settle(tester);
      expect(find.byTooltip('Remove Field 18'), findsOneWidget);
      await tester.tap(find.byTooltip('Remove Field 18'));
      await settle(tester);
      await tester.tap(find.text('Remove'));
      await settle(tester);
      expect(
        await (app.db.select(
          app.db.customFields,
        )..where((f) => f.fieldName.equals('Field 18'))).get(),
        isEmpty,
      );
      expect(tester.takeException(), isNull);
      await finish(tester);
    },
  );
  testWidgets('blank fields stay visible when moved to the first position', (
    tester,
  ) async {
    await app.db.customStatement(
      "INSERT INTO custom_fields (alter_id, field_name, field_value, sort_order) VALUES (1, 'Filled', 'Value', 1), (1, 'Blank', NULL, 2)",
    );
    final member = (await app.db.select(app.db.alters).get()).first;
    await mount(tester, AlterProfilePage(alter: member));
    await tester.tap(find.text('DETAILS'));
    await settle(tester);
    tester
        .widget<ReorderableListView>(find.byType(ReorderableListView).first)
        .onReorder!(1, 0);
    await settle(tester);
    final blank = (await (app.db.select(
      app.db.customFields,
    )..where((f) => f.fieldName.equals('Blank'))).get()).single;
    expect(blank.sortOrder, 1);
    expect(find.byTooltip('Edit Blank'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('adding a member from a template applies its field contents', (
    tester,
  ) async {
    await app.db.customStatement(
      "INSERT INTO custom_fields (alter_id, field_name, field_value, is_private, sort_order) VALUES (1, 'Role', 'Host', 1, 1)",
    );
    final member = (await app.db.select(app.db.alters).get()).first;
    await saveTemplateFromAlter(
      alter: member,
      templateName: 'Example',
      role: null,
    );
    await mount(
      tester,
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              builder: (_) => const AlterModal(),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await settle(tester);
    await tester.tap(find.text('Use Template').first);
    await settle(tester);
    await tester.tap(find.text('Example'));
    await settle(tester);
    await tester.enterText(
      find.widgetWithText(TextField, 'Name *'),
      'New member',
    );
    final button = find.widgetWithText(ElevatedButton, 'Add Member');
    await tester.scrollUntilVisible(
      button,
      400,
      scrollable: find
          .descendant(
            of: find.byType(AlterModal),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    expect(tester.widget<ElevatedButton>(button).onPressed, isNotNull);
    await tester.tap(button);
    await settle(tester);
    final created = (await (app.db.select(
      app.db.alters,
    )..where((a) => a.name.equals('New member'))).get()).single;
    final fields = await (app.db.select(
      app.db.customFields,
    )..where((f) => f.alterId.equals(created.alterId))).get();
    expect(fields.single.fieldValue, 'Host');
    expect(fields.single.isPrivate, isTrue);
    await finish(tester);
  });
  test(
    'date fields read saved day-month-year values and reject invalid dates',
    () {
      expect(CustomFieldService.parseDate('12/03/2000'), DateTime(2000, 3, 12));
      expect(CustomFieldService.parseDate('2000-03-12'), DateTime(2000, 3, 12));
      expect(CustomFieldService.parseDate('31/02/2000'), isNull);
    },
  );

  test(
    'stale field deletion preserves newer values and valid deletion is scoped',
    () async {
      final service = CustomFieldService(app.db);
      await service.saveGlobal(name: 'Role', type: 'text');
      final global = (await service.globals()).single;
      final local = (await (app.db.select(
        app.db.customFields,
      )..where((f) => f.alterId.equals(1))).get()).single;
      await app.db.customStatement(
        "UPDATE custom_fields SET field_value = 'Changed' WHERE field_id = ?",
        [local.fieldId],
      );
      await expectLater(service.deleteField(local), throwsFormatException);
      final updated = (await (app.db.select(
        app.db.customFields,
      )..where((f) => f.alterId.equals(1))).get()).single;
      await service.deleteField(updated);
      expect(await service.globals(), [global]);
      expect(
        await (app.db.select(
          app.db.customFields,
        )..where((f) => f.alterId.equals(2))).get(),
        hasLength(1),
      );
      await service.saveGlobal(expected: global, name: 'Roles', type: 'text');
      await expectLater(service.deleteField(global), throwsFormatException);
      await service.deleteField((await service.globals()).single);
      expect(await app.db.select(app.db.customFields).get(), isEmpty);
    },
  );

  testWidgets('date editor starts on the saved date', (tester) async {
    await app.db.customStatement(
      "INSERT INTO custom_fields (alter_id, field_name, field_type, field_value, sort_order) VALUES (1, 'Birthday', 'date', '12/03/2000', 1)",
    );
    final member = (await app.db.select(app.db.alters).get()).first;
    await mount(tester, AlterProfilePage(alter: member));
    await tester.tap(find.text('DETAILS'));
    await settle(tester);
    await tester.tap(find.byTooltip('Edit Birthday'));
    await settle(tester);
    expect(
      tester
          .widget<DatePickerDialog>(find.byType(DatePickerDialog))
          .initialDate,
      DateTime(2000, 3, 12),
    );
    await finish(tester);
  });
}
