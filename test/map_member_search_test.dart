import 'package:drift/drift.dart' show driftRuntimeOptions, Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:multiplicity/database/database.dart';
import 'package:multiplicity/main.dart' as app;
import 'package:multiplicity/services/accessibility_service.dart';
import 'package:multiplicity/views/members.dart';
import 'package:multiplicity/views/relationship_map.dart';
import 'package:multiplicity/services/member_search_service.dart';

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

  Future<void> seedSearch() async {
    await app.db.customStatement(
      "INSERT INTO tags (tag_id, system_id, name) VALUES (1, 1, 'Care'), (2, 1, 'Work')",
    );
    await app.db.customStatement(
      'INSERT INTO alter_tags (alter_id, tag_id) VALUES (1, 1), (1, 2), (2, 1)',
    );
    await app.db.customStatement(
      "INSERT INTO custom_fields (alter_id, field_name, field_value, is_private) VALUES (1, 'Role', 'Gardener', 0), (2, 'Role', 'Secret keeper', 1), (0, 'Global', 'Global-only value', 0)",
    );
  }

  test(
    'member search combines all tags with values and excludes private fields by default',
    () async {
      await seedSearch();
      final service = MemberSearchService(app.db);
      final members = await app.db.select(app.db.alters).get();
      expect(
        (await service.filter(
          members,
          query: 'GARDEN',
          tagIds: {1, 2},
        )).map((a) => a.alterId),
        [1],
      );
      expect(
        await service.filter(members, query: 'Robin', tagIds: {1, 2}),
        isEmpty,
      );
      expect(await service.filter(members, query: 'secret'), isEmpty);
      expect(
        (await service.filter(
          members,
          query: 'secret',
          includePrivate: true,
        )).map((a) => a.alterId),
        [2],
      );
      expect(await service.filter(members, query: 'Global-only'), isEmpty);
      expect(await service.filter(members, query: '%'), isEmpty);
    },
  );

  testWidgets(
    'member filters apply together and reset without losing text search',
    (tester) async {
      await seedSearch();
      await mount(tester, const MembersPage());
      await tester.tap(find.text('Filter members'));
      await settle(tester);
      await tester.tap(find.text('Work'));
      await tester.tap(find.text('Apply'));
      await settle(tester);
      expect(find.text('Alex'), findsWidgets);
      expect(find.text('Robin'), findsNothing);
      await tester.enterText(find.byType(TextField).first, 'secret');
      await tester.pump(const Duration(milliseconds: 350));
      await settle(tester);
      expect(
        find.text('No members match your search and tags.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Filter members (1 tags)'));
      await settle(tester);
      await tester.tap(find.text('Reset filters'));
      await tester.tap(find.text('Include private custom fields'));
      await tester.tap(find.text('Apply'));
      await settle(tester);
      expect(find.text('Robin'), findsWidgets);
      expect(find.text('Alex'), findsNothing);
      await finish(tester);
    },
  );

  testWidgets(
    'field search and relationship map update after database changes',
    (tester) async {
      await seedSearch();
      await mount(tester, const MembersPage());
      await tester.enterText(find.byType(TextField).first, 'Gardener');
      await tester.pump(const Duration(milliseconds: 350));
      await settle(tester);
      expect(find.text('Alex'), findsWidgets);
      await (app.db.update(app.db.customFields)
            ..where((f) => f.alterId.equals(1)))
          .write(const CustomFieldsCompanion(fieldValue: Value('Writer')));
      await settle(tester);
      expect(
        find.text('No members match your search and tags.'),
        findsOneWidget,
      );
      await finish(tester);
      await app.db
          .into(app.db.directRelationships)
          .insert(
            DirectRelationshipsCompanion.insert(
              systemId: 1,
              fromAlterId: 1,
              toAlterId: 2,
              label: 'Family',
            ),
          );
      await mount(tester, const RelationshipMapPage());
      expect(find.text('Family'), findsOneWidget);
      await (app.db.delete(
        app.db.alters,
      )..where((a) => a.alterId.equals(2))).go();
      await settle(tester);
      expect(
        find.textContaining('No direct relationships match'),
        findsOneWidget,
      );
      await finish(tester);
    },
  );

  testWidgets('map supports focus, search, zoom and relationship editing', (
    tester,
  ) async {
    await app.db.customStatement(
      "INSERT INTO direct_relationships (system_id, from_alter_id, to_alter_id, label, mutual) VALUES (1, 1, 2, 'supports', 0)",
    );
    await mount(tester, const RelationshipMapPage());
    expect(find.text('Alex'), findsOneWidget);
    expect(find.text('Robin'), findsOneWidget);
    expect(find.text('supports'), findsOneWidget);
    await tester.tap(find.byTooltip('Zoom in'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Fit map'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alex'));
    await tester.pumpAndSettle();
    expect(find.text('Show all'), findsOneWidget);
    await tester.tap(find.text('supports'));
    await settle(tester);
    expect(find.text('Edit relationship'), findsOneWidget);
    Navigator.of(tester.element(find.text('Edit relationship'))).pop();
    await settle(tester);
    await tester.enterText(find.byType(TextField).first, 'absent');
    await settle(tester);
    expect(
      find.textContaining('No direct relationships match'),
      findsOneWidget,
    );
    await finish(tester);
  });

  testWidgets('map fits a narrow screen with enlarged text', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await app.db.customStatement(
      "INSERT INTO direct_relationships (system_id, from_alter_id, to_alter_id, label, mutual) VALUES (1, 1, 2, 'Friends', 1)",
    );
    await mount(tester, const RelationshipMapPage(), scale: 1.5);
    expect(tester.takeException(), isNull);
    expect(find.text('Friends'), findsOneWidget);
    addTearDown(tester.view.resetViewInsets);
    tester.view.viewInsets = const FakeViewPadding(bottom: 280);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await finish(tester);
  });
}
