import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:multiplicity/database/database.dart';
import 'package:multiplicity/main.dart' as app;
import 'package:multiplicity/services/accessibility_service.dart';
import 'package:multiplicity/views/members.dart';
import 'package:multiplicity/views/tags.dart';
import 'package:multiplicity/views/relationships.dart';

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
    'member sorting and fronting visibility persist and pins move first',
    (tester) async {
      await app.db.customStatement(
        'UPDATE alters SET created_at = alter_id * 100',
      );
      await app.db.customStatement(
        'INSERT INTO front_entries (system_id, alter_id, start_time) VALUES (1, 2, 100)',
      );
      await mount(tester, const MembersPage());
      await tester.tap(find.byIcon(Icons.sort));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Date added (newest)'));
      await tester.tap(find.text('Show fronting section'));
      await tester.tap(find.text('Save'));
      await settle(tester);
      expect(
        tester.getTopLeft(find.text('Robin')).dy,
        lessThan(tester.getTopLeft(find.text('Alex')).dy),
      );
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('members_sort'), 'dateNewest');
      expect(prefs.getBool('members_show_fronting'), false);
      await tester.tap(find.byTooltip('Pin member').last);
      await settle(tester);
      expect(
        tester.getTopLeft(find.text('Alex')).dy,
        lessThan(tester.getTopLeft(find.text('Robin')).dy),
      );
      await finish(tester);
      await mount(tester, const MembersPage());
      expect(
        tester.getTopLeft(find.text('Alex')).dy,
        lessThan(tester.getTopLeft(find.text('Robin')).dy),
      );
      await tester.tap(find.byIcon(Icons.sort));
      await tester.pumpAndSettle();
      expect(
        tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
        false,
      );
      await tester.tap(find.text('Cancel'));
      await settle(tester);
      await tester.tap(find.byTooltip('Unpin member'));
      await settle(tester);
      expect(
        tester.getTopLeft(find.text('Robin')).dy,
        lessThan(tester.getTopLeft(find.text('Alex')).dy),
      );
      await finish(tester);
    },
  );

  testWidgets('tags use confirmed buttons and remove assignments together', (
    tester,
  ) async {
    await app.db.customStatement(
      "INSERT INTO tags (tag_id, system_id, name) VALUES (1, 1, 'Care')",
    );
    await app.db.customStatement(
      'INSERT INTO alter_tags (alter_id, tag_id) VALUES (1, 1)',
    );
    await app.db.customStatement(
      "INSERT INTO journal_entries (journal_id, system_id, content) VALUES (1, 1, X'00')",
    );
    await app.db.customStatement(
      'INSERT INTO journal_tags (journal_id, tag_id) VALUES (1, 1)',
    );
    await mount(tester, const TagsPage());
    expect(find.byType(Dismissible), findsNothing);
    await tester.tap(find.byTooltip('Delete tag'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await settle(tester);
    expect(await app.db.select(app.db.tags).get(), hasLength(1));
    await tester.tap(find.byTooltip('Delete tag'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await settle(tester);
    expect(await app.db.select(app.db.tags).get(), isEmpty);
    expect(await app.db.select(app.db.alterTags).get(), isEmpty);
    expect(await app.db.select(app.db.journalTags).get(), isEmpty);
    expect(await app.db.select(app.db.journalEntries).get(), hasLength(1));
    expect(await app.db.select(app.db.alters).get(), hasLength(2));
    await finish(tester);
  });

  testWidgets('failed tag deletion keeps assignments and reports the failure', (
    tester,
  ) async {
    await app.db.customStatement(
      "INSERT INTO tags (tag_id, system_id, name) VALUES (1, 1, 'Care')",
    );
    await app.db.customStatement(
      'INSERT INTO alter_tags (alter_id, tag_id) VALUES (1, 1)',
    );
    await app.db.customStatement(
      "CREATE TRIGGER fail_tag_delete BEFORE DELETE ON tags BEGIN SELECT RAISE(ABORT, 'Test failure'); END",
    );
    await mount(tester, const TagsPage());
    await tester.tap(find.byTooltip('Delete tag'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await settle(tester);
    expect(await app.db.select(app.db.tags).get(), hasLength(1));
    expect(await app.db.select(app.db.alterTags).get(), hasLength(1));
    expect(
      find.text('Unable to delete the tag. Nothing was removed. Please retry.'),
      findsOneWidget,
    );
    await finish(tester);
  });

  testWidgets('relationship groups use explicit confirmed deletion', (
    tester,
  ) async {
    await app.db.customStatement(
      "INSERT INTO relationship_groups (system_id, name, created_at) VALUES (1, 'Family', 100)",
    );
    await mount(tester, const RelationshipsPage());
    expect(find.byType(Dismissible), findsNothing);
    await tester.tap(find.byTooltip('Delete relationship group'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await settle(tester);
    expect(find.text('Family'), findsOneWidget);
    await tester.tap(find.byTooltip('Delete relationship group'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await settle(tester);
    expect(await app.db.select(app.db.relationshipGroups).get(), isEmpty);
    expect(await app.db.select(app.db.alters).get(), hasLength(2));
    await finish(tester);
  });
}
