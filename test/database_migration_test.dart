import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'dart:io';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multiplicity/database/database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  for (final version in [11, 20, 21, 22, 23, 24]) {
    test(
      'upgrade from $version preserves and reveals roomless chat history',
      () async {
        final temporary = await Directory.systemTemp.createTemp(
          'hivemind_migration_',
        );
        final file = File('${temporary.path}/test.sqlite');
        var db = AppDatabase.forTesting(NativeDatabase(file));
        try {
          await db.customSelect('SELECT 1').get();
          await db.customStatement(
            "INSERT INTO alters (system_id, name) VALUES (1, 'Alex')",
          );
          await db.customStatement(
            "INSERT INTO chat_messages (system_id, alter_id, content, created_at) VALUES (1, 1, 'Old message', 1234)",
          );
          if (version == 11) {
            await db.customStatement(
              'ALTER TABLE chat_messages DROP COLUMN room_id',
            );
          }
          if (version == 21) {
            await db.customStatement(
              'DROP TRIGGER delete_direct_relationships',
            );
            await db.customStatement('DROP TABLE direct_relationships');
          }
          if (version == 22) {
            await db.customStatement('DROP TRIGGER record_front_initial');
            await db.customStatement('DROP TRIGGER record_front_change');
            await db.customStatement('DROP TRIGGER delete_front_changes');
            await db.customStatement('DROP TABLE front_changes');
          }
          await db.customStatement(
            'ALTER TABLE system_table DROP COLUMN status',
          );
          await db.customStatement(
            'ALTER TABLE journal_entries DROP COLUMN is_pinned',
          );
          await db.customStatement('PRAGMA user_version = $version');
          await db.close();
          db = AppDatabase.forTesting(NativeDatabase(file));
          final messages = await db.select(db.chatMessages).get();
          expect(messages.single.content, 'Old message');
          expect((await db.select(db.systemTable).get()).single.status, isNull);
          expect(await db.select(db.directRelationships).get(), isEmpty);
          expect(messages.single.roomId, isNotNull);
          expect(messages.single.createdAt.millisecondsSinceEpoch, 1234000);
          final room = (await db.select(db.chatRooms).get()).single;
          expect(messages.single.roomId, room.roomId);
          expect(
            await db.customSelect('PRAGMA foreign_key_check').get(),
            isEmpty,
          );
          await db.close();
          db = AppDatabase.forTesting(NativeDatabase(file));
          expect(await db.select(db.chatMessages).get(), hasLength(1));
          expect(await db.select(db.chatRooms).get(), hasLength(1));
        } finally {
          await db.close();
          await temporary.delete(recursive: true);
        }
      },
    );
  }

  test(
    'missing historical columns are added without swallowing unrelated schema failures',
    () async {
      final temporary = await Directory.systemTemp.createTemp(
        'hivemind_migration_',
      );
      final file = File('${temporary.path}/test.sqlite');
      var db = AppDatabase.forTesting(NativeDatabase(file));
      try {
        await db.customSelect('SELECT 1').get();
        await db.customStatement(
          "INSERT INTO alters (system_id, name) VALUES (1, 'Keep this member')",
        );
        await db.customStatement('ALTER TABLE alters DROP COLUMN banner_url');
        await db.customStatement('DROP TRIGGER record_front_initial');
        await db.customStatement('DROP TRIGGER record_front_change');
        await db.customStatement('ALTER TABLE front_entries DROP COLUMN mood');
        await db.customStatement('DROP TABLE relationship_notes');
        await db.customStatement('PRAGMA user_version = 3');
        await db.close();
        db = AppDatabase.forTesting(NativeDatabase(file));
        expect(
          (await db.select(db.alters).get()).single.name,
          'Keep this member',
        );
        expect(await db.select(db.frontEntries).get(), isEmpty);
        expect(await db.select(db.relationshipNotes).get(), isEmpty);
      } finally {
        await db.close();
        await temporary.delete(recursive: true);
      }
    },
  );
}
