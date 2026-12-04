import 'package:drift/drift.dart' show driftRuntimeOptions, Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:multiplicity/database/database.dart';
import 'package:multiplicity/main.dart' as app;
import 'package:multiplicity/services/accessibility_service.dart';
import 'package:multiplicity/views/inner_chat.dart';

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

  Future<void> openRoom(WidgetTester tester) async {
    await app.db.customStatement(
      "INSERT INTO chat_rooms (room_id, system_id, name) VALUES (99, 1, 'Test room')",
    );
    await mount(tester, const InnerChatPage());
    await tester.tap(find.text('Test room'));
    await settle(tester);
  }

  testWidgets(
    'rapid send taps save one message and failed sends preserve drafts',
    (tester) async {
      await openRoom(tester);
      await tester.tap(find.text('Who is speaking?'));
      await settle(tester);
      await tester.tap(find.text('Alex'));
      await settle(tester);
      await tester.enterText(find.byType(TextField), 'One message');
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.tap(find.byIcon(Icons.send_rounded));
      await settle(tester);
      expect(await app.db.select(app.db.chatMessages).get(), hasLength(1));
      await app.db.customStatement(
        "CREATE TRIGGER fail_chat_send BEFORE INSERT ON chat_messages BEGIN SELECT RAISE(ABORT, 'Test write failure'); END",
      );
      await tester.enterText(find.byType(TextField), 'Keep this draft');
      await tester.tap(find.byIcon(Icons.send_rounded));
      await settle(tester);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'Keep this draft',
      );
      expect(
        find.text('Unable to send. Your draft has been kept. Please retry.'),
        findsOneWidget,
      );
      expect(await app.db.select(app.db.chatMessages).get(), hasLength(1));
      await finish(tester);
    },
  );

  testWidgets('message deletion requires explicit confirmation', (
    tester,
  ) async {
    await openRoom(tester);
    await app.db
        .into(app.db.chatMessages)
        .insert(
          ChatMessagesCompanion.insert(
            systemId: 1,
            roomId: const Value(99),
            content: 'Keep me',
          ),
        );
    await settle(tester);
    await tester.longPress(find.text('Keep me'));
    await tester.pumpAndSettle();
    expect(await app.db.select(app.db.chatMessages).get(), hasLength(1));
    await tester.tap(find.text('Cancel'));
    await settle(tester);
    expect(find.text('Keep me'), findsOneWidget);
    await tester.longPress(find.text('Keep me'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await settle(tester);
    expect(await app.db.select(app.db.chatMessages).get(), isEmpty);
    await finish(tester);
  });

  testWidgets('incoming messages preserve position while reading history', (
    tester,
  ) async {
    await openRoom(tester);
    for (var i = 0; i < 40; i++) {
      await app.db
          .into(app.db.chatMessages)
          .insert(
            ChatMessagesCompanion.insert(
              systemId: 1,
              roomId: const Value(99),
              content: 'History $i',
            ),
          );
    }
    await settle(tester);
    final list = find.byType(ListView).last;
    final controller = tester.widget<ListView>(list).controller!;
    controller.jumpTo(0);
    await tester.pumpAndSettle();
    await app.db
        .into(app.db.chatMessages)
        .insert(
          ChatMessagesCompanion.insert(
            systemId: 1,
            roomId: const Value(99),
            content: 'Incoming',
          ),
        );
    await settle(tester);
    expect(controller.offset, 0);
    await finish(tester);
  });

  testWidgets('composer stays above the keyboard on a small screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    await openRoom(tester);
    tester.view.viewInsets = const FakeViewPadding(bottom: 280);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final bottom = tester.getBottomRight(find.byType(TextField)).dy;
    expect(bottom, lessThanOrEqualTo(360));
    expect(bottom, greaterThan(310));
    await finish(tester);
  });

  testWidgets('messages show full local dates across year boundaries', (
    tester,
  ) async {
    await openRoom(tester);
    final dates = [DateTime(2025, 12, 31, 23, 59), DateTime(2026, 1, 1, 0, 1)];
    for (var i = 0; i < dates.length; i++) {
      await app.db
          .into(app.db.chatMessages)
          .insert(
            ChatMessagesCompanion.insert(
              systemId: 1,
              content: 'Message $i',
              roomId: const Value(99),
              alterId: const Value(1),
              createdAt: Value(dates[i]),
            ),
          );
    }
    await settle(tester);
    expect(find.text('31/12/2025 · 23:59'), findsOneWidget);
    expect(find.text('01/01/2026 · 00:01'), findsOneWidget);
    expect(find.text('Message 0'), findsOneWidget);
    expect(find.text('Message 1'), findsOneWidget);
    await finish(tester);
  });

  testWidgets(
    'picker prioritises current fronts, keeps search and refreshes on reopening',
    (tester) async {
      await app.db.customStatement(
        "INSERT INTO front_entries (system_id, alter_id, start_time) VALUES (1, 2, 100)",
      );
      await openRoom(tester);
      await tester.tap(find.text('Who is speaking?'));
      await settle(tester);
      expect(
        tester.getTopLeft(find.text('Robin')).dy,
        lessThan(tester.getTopLeft(find.text('Alex')).dy),
      );
      expect(find.text('Fronting now'), findsOneWidget);
      await tester.enterText(find.byType(TextField).last, 'alex');
      await tester.pumpAndSettle();
      expect(find.text('Alex'), findsOneWidget);
      expect(find.text('Robin'), findsNothing);
      await tester.tap(find.text('Alex'));
      await settle(tester);
      expect(find.text('Sending as Alex'), findsOneWidget);
      await app.db.customStatement('UPDATE front_entries SET end_time = 200');
      await tester.tap(find.text('Sending as Alex'));
      await settle(tester);
      expect(find.text('Fronting now'), findsNothing);
      expect(
        tester.getTopLeft(find.text('Alex')).dy,
        lessThan(tester.getTopLeft(find.text('Robin')).dy),
      );
      await finish(tester);
    },
  );
}
