import 'dart:convert';
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multiplicity/database/database.dart';
import 'package:multiplicity/services/backup_codec.dart';
import 'package:multiplicity/services/data_snapshot.dart';
import 'package:multiplicity/services/encryption.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory temporary;
  late AppDatabase source;
  late AppDatabase target;
  late EncryptionService oldKey;
  late EncryptionService newKey;
  late DataSnapshot snapshots;

  setUp(() async {
    temporary = await Directory.systemTemp.createTemp('hivemind_test_');
    source = AppDatabase.forTesting(NativeDatabase.memory());
    target = AppDatabase.forTesting(NativeDatabase.memory());
    oldKey = EncryptionService.withKey(Uint8List.fromList(List.filled(32, 1)));
    newKey = EncryptionService.withKey(Uint8List.fromList(List.filled(32, 2)));
    snapshots = DataSnapshot(
      source,
      oldKey,
      Directory('${temporary.path}/source'),
    );
    await source.customSelect('SELECT 1').get();
    await target.customSelect('SELECT 1').get();
  });

  tearDown(() async {
    await source.close();
    await target.close();
    await temporary.delete(recursive: true);
  });

  Future<void> seed() async {
    await source.customStatement(
      "UPDATE system_table SET status = 'Resting together'",
    );
    await source.customStatement(
      "INSERT INTO subsystems (subsystem_id, system_id, name) VALUES (1, 1, 'Parent')",
    );
    await source.customStatement(
      "INSERT INTO subsystems (subsystem_id, system_id, parent_subsystem_id, name, profile_text, show_on_map) VALUES (2, 1, 1, 'Child', 'Profile', 0)",
    );
    await source.customStatement(
      "INSERT INTO alters (alter_id, system_id, subsystem_id, name, banner_url, is_pinned) VALUES (1, 1, 2, 'Alex', 'https://example.com/banner.png', 1)",
    );
    await source.customStatement(
      "INSERT INTO tags (tag_id, system_id, name) VALUES (1, 1, 'Tag')",
    );
    await source.customStatement('INSERT INTO alter_tags VALUES (1, 1)');
    await source.customStatement(
      'INSERT INTO alter_subsystems VALUES (1, 1), (1, 2)',
    );
    await source.customStatement(
      "INSERT INTO front_entries (entry_id, system_id, alter_id, start_time, end_time, mood, energy, notes) VALUES (1, 1, 1, 1000, 2000, 3, 4, 'Notes')",
    );
    await source
        .into(source.journalEntries)
        .insert(
          JournalEntriesCompanion.insert(
            systemId: 1,
            alterId: const Value(1),
            title: const Value('Private journal'),
            content: oldKey.encrypt(
              Uint8List.fromList(utf8.encode('Journal secret')),
            ),
            isPrivate: const Value(true),
            createdAt: Value(DateTime.fromMillisecondsSinceEpoch(3000000)),
          ),
        );
    await source.customStatement('INSERT INTO journal_tags VALUES (1, 1)');
    await source.customStatement(
      "INSERT INTO custom_fields (alter_id, field_name, field_value, is_private, sort_order) VALUES (0, 'Global', NULL, 1, 4), (1, 'Role', 'Host', 1, 7)",
    );
    await source.customStatement(
      "INSERT INTO relationship_groups (relationship_group_id, system_id, name, colour, description, created_at) VALUES (1, 1, 'Family', '#abc123', 'Together', 4000)",
    );
    await source.customStatement(
      "INSERT INTO relationship_members (group_id, alter_id, role) VALUES (1, 1, 'Sibling')",
    );
    await source.customStatement(
      "INSERT INTO relationship_notes (group_id, content, created_at) VALUES (1, 'A note', 5000)",
    );
    await source.customStatement(
      "INSERT INTO chat_messages (system_id, room_id, alter_id, content, created_at) VALUES (1, 1, 1, 'Keep this chat', 6000)",
    );
    await source.customStatement(
      "INSERT INTO alter_templates (template_name, custom_fields_json) VALUES ('Member template', '{\"Role\":\"Helper\"}')",
    );
    await source.customStatement(
      "INSERT INTO text_templates (name, content) VALUES ('Text template', 'Useful text')",
    );
  }

  test(
    'schema 21 backups restore with an empty direct relationship table',
    () async {
      await seed();
      final payload = await snapshots.capture({});
      payload['schema_version'] = 21;
      (payload['tables'] as Map).remove('direct_relationships');
      (payload['tables'] as Map).remove('front_changes');
      await snapshots.validate(payload);
      await DataSnapshot(
        target,
        newKey,
        Directory('${temporary.path}/old'),
      ).restore(payload);
      expect(await target.select(target.alters).get(), hasLength(1));
      expect(await target.select(target.directRelationships).get(), isEmpty);
    },
  );

  test('schema 24 backup restores journals without inventing pins', () async {
    await seed();
    final payload = await snapshots.capture({});
    payload['schema_version'] = 24;
    for (final row in (payload['tables'] as Map)['journal_entries'] as List) {
      (row as Map).remove('is_pinned');
    }
    await DataSnapshot(
      target,
      newKey,
      Directory('${temporary.path}/schema24'),
    ).restore(payload);
    expect(
      (await target.select(target.journalEntries).get()).single.isPinned,
      false,
    );
  });

  test('schema 23 backup restores with no system status', () async {
    await seed();
    final payload = await snapshots.capture({});
    payload['schema_version'] = 23;
    for (final row in (payload['tables'] as Map)['system_table'] as List) {
      (row as Map).remove('status');
    }
    await DataSnapshot(
      target,
      newKey,
      Directory('${temporary.path}/schema23'),
    ).restore(payload);
    expect(
      (await target.select(target.systemTable).get()).single.status,
      equals(null),
    );
    expect(await target.select(target.alters).get(), hasLength(1));
  });

  test('schema 22 restore does not invent earlier session changes', () async {
    await seed();
    final payload = await snapshots.capture({});
    payload['schema_version'] = 22;
    (payload['tables'] as Map).remove('front_changes');
    await snapshots.validate(payload);
    await DataSnapshot(
      target,
      newKey,
      Directory('${temporary.path}/schema22'),
    ).restore(payload);
    expect(await target.select(target.frontEntries).get(), hasLength(1));
    expect(await target.select(target.frontChanges).get(), isEmpty);
    await target.customStatement(
      "UPDATE front_entries SET status = 'Updated after restore'",
    );
    expect(await target.select(target.frontChanges).get(), hasLength(1));
  });

  test(
    'every table and field survives restore with a different journal key',
    () async {
      await seed();
      await source.customStatement('UPDATE journal_entries SET is_pinned = 1');
      await source.customStatement(
        "INSERT INTO alters (alter_id, system_id, name) VALUES (2, 1, 'Robin')",
      );
      await source.customStatement(
        "INSERT INTO direct_relationships (system_id, from_alter_id, to_alter_id, label, mutual, notes) VALUES (1, 1, 2, 'protects', 0, 'Preserve direction')",
      );
      await source.customStatement(
        "UPDATE front_entries SET status = 'Changed status', mood = 5",
      );
      final payload = await snapshots.capture({
        'sys_name': 'Our system',
        'members_sort': 'dateNewest',
        'members_show_fronting': false,
        'a11y_font_size': 2,
      });
      await snapshots.validate(payload);
      final restore = DataSnapshot(
        target,
        newKey,
        Directory('${temporary.path}/target'),
      );
      final prefs = await restore.restore(payload);
      expect(prefs['sys_name'], 'Our system');
      expect(prefs['members_sort'], 'dateNewest');
      expect(prefs['members_show_fronting'], false);
      for (final table in source.allTables) {
        final name = table.actualTableName;
        final before = await source.customSelect('SELECT * FROM "$name"').get();
        final after = await target.customSelect('SELECT * FROM "$name"').get();
        expect(after.length, before.length, reason: name);
        for (var i = 0; i < before.length; i++) {
          final original = Map<String, dynamic>.from(before[i].data);
          final restored = Map<String, dynamic>.from(after[i].data);
          if (name == 'journal_entries') {
            expect(
              utf8.decode(newKey.decrypt(restored['content'] as Uint8List)),
              'Journal secret',
            );
            expect(
              () => oldKey.decrypt(restored['content'] as Uint8List),
              throwsA(anything),
            );
            original.remove('content');
            restored.remove('content');
          }
          expect(restored, original, reason: name);
        }
      }
      await restore.restore(payload);
      expect(await target.select(target.chatMessages).get(), hasLength(1));
      expect(await target.select(target.journalEntries).get(), hasLength(1));
      expect(
        (await target
            .customSelect(
              "SELECT value FROM app_metadata WHERE key='pending_preferences'",
            )
            .get()),
        hasLength(1),
      );
    },
  );

  test(
    'password encryption rejects wrong passwords and tampered content',
    () async {
      final payload = await snapshots.capture({});
      final bytes = await BackupCodec.encode(payload, 'a long test password');
      expect(utf8.decode(bytes), isNot(contains('My System')));
      expect(await BackupCodec.decode(bytes, 'a long test password'), payload);
      await expectLater(
        BackupCodec.decode(bytes, 'wrong password here'),
        throwsFormatException,
      );
      final envelope = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      final content = base64Decode(envelope['payload'] as String);
      content[0] ^= 1;
      envelope['payload'] = base64Encode(content);
      await expectLater(
        BackupCodec.decode(
          Uint8List.fromList(utf8.encode(jsonEncode(envelope))),
          'a long test password',
        ),
        throwsFormatException,
      );
    },
  );

  test(
    'damaged links and duplicate keys cannot replace existing records',
    () async {
      await seed();
      final payload = await snapshots.capture({});
      await target.customStatement(
        "INSERT INTO alters (system_id, name) VALUES (1, 'Keep me')",
      );
      final rows = (payload['tables'] as Map)['front_entries'] as List;
      (rows.first as Map)['alter_id'] = 999;
      await expectLater(
        DataSnapshot(target, newKey, temporary).restore(payload),
        throwsFormatException,
      );
      expect((await target.select(target.alters).get()).single.name, 'Keep me');
      (rows.first as Map)['alter_id'] = 1;
      final members = (payload['tables'] as Map)['alters'] as List;
      members.add(Map<String, dynamic>.from(members.first as Map));
      await expectLater(
        DataSnapshot(target, newKey, temporary).restore(payload),
        throwsA(anything),
      );
      expect((await target.select(target.alters).get()).single.name, 'Keep me');
    },
  );

  test('images are portable and unsafe attachment names are rejected', () async {
    final folder = await Directory(
      '${snapshots.documents.path}/avatars',
    ).create(recursive: true);
    final file = await File(
      '${folder.path}/1234567890123.png',
    ).writeAsBytes([1, 2, 3, 4]);
    await File('${folder.path}/unrelated.txt').writeAsString('Do not include');
    await source.customStatement(
      'INSERT INTO alters (system_id, name, avatar_path, description) VALUES (?, ?, ?, ?)',
      [1, 'Alex', file.path, '![image](${file.path})'],
    );
    final payload = await snapshots.capture({'sys_avatar_path': file.path});
    expect((payload['assets'] as Map).length, 1);
    final restore = DataSnapshot(
      target,
      newKey,
      Directory('${temporary.path}/target'),
    );
    final prefs = await restore.restore(payload);
    final member = (await target.select(target.alters).get()).single;
    expect(await File(member.avatarPath!).readAsBytes(), [1, 2, 3, 4]);
    expect(member.description, contains(member.avatarPath!));
    expect(prefs['sys_avatar_path'], member.avatarPath);
    await restore.restore(payload);
    expect(await restore.managedFiles(), hasLength(1));
    (payload['assets'] as Map)['../escape.png'] = base64Encode([1]);
    await expectLater(restore.restore(payload), throwsFormatException);
    expect(await File('${temporary.path}/escape.png').exists(), false);
  });

  test(
    'wipe removes every user table and seeds a usable primary system',
    () async {
      await seed();
      await source.customStatement(
        "INSERT INTO import_records VALUES ('pk', 'alters', 'remote', 1)",
      );
      await snapshots.wipeDatabase();
      for (final table in source.allTables) {
        final rows = await source
            .customSelect('SELECT * FROM "${table.actualTableName}"')
            .get();
        expect(
          rows.length,
          ['system_table', 'chat_rooms'].contains(table.actualTableName)
              ? 1
              : 0,
          reason: table.actualTableName,
        );
      }
      expect(
        (await source.select(source.systemTable).get()).single.systemId,
        1,
      );
      expect(
        await source.customSelect('SELECT * FROM import_records').get(),
        isEmpty,
      );
      expect(
        await source
            .customSelect("SELECT * FROM app_metadata WHERE key='wipe_pending'")
            .get(),
        hasLength(1),
      );
      expect(
        await source.customSelect('PRAGMA foreign_key_check').get(),
        isEmpty,
      );
    },
  );

  test(
    'legacy journal backups stop safely when the original key is unavailable',
    () async {
      final legacy = {
        'app': 'multiplicity',
        'backup_version': 1,
        'journal_entries': [
          {
            'journal_id': 1,
            'system_id': 1,
            'content': base64Encode(
              oldKey.encrypt(Uint8List.fromList(utf8.encode('Old secret'))),
            ),
            'created_at': '2026-01-01T00:00:00Z',
          },
        ],
      };
      final converted = snapshots.convertLegacy(legacy);
      await snapshots.validate(converted);
      expect(
        (converted['tables'] as Map)['journal_entries'][0]['content'],
        'Old secret',
      );
      expect(
        () => DataSnapshot(target, newKey, temporary).convertLegacy(legacy),
        throwsFormatException,
      );
    },
  );
  test(
    'a failed database commit removes new images and preserves current data',
    () async {
      final folder = await Directory(
        '${snapshots.documents.path}/avatars',
      ).create(recursive: true);
      final image = await File(
        '${folder.path}/1234567890123.png',
      ).writeAsBytes([9, 8, 7]);
      await source.customStatement(
        'INSERT INTO alters (system_id, name, avatar_path) VALUES (?, ?, ?)',
        [1, 'New member', image.path],
      );
      final payload = await snapshots.capture({});
      await target.customStatement(
        "INSERT INTO alters (system_id, name) VALUES (1, 'Keep me')",
      );
      await target.customStatement(
        "CREATE TRIGGER reject_restore BEFORE INSERT ON alters BEGIN SELECT RAISE(ABORT, 'Simulated disk failure'); END",
      );
      final restore = DataSnapshot(
        target,
        newKey,
        Directory('${temporary.path}/target'),
      );
      await expectLater(restore.restore(payload), throwsA(anything));
      expect((await target.select(target.alters).get()).single.name, 'Keep me');
      expect(await restore.managedFiles(), isEmpty);
      expect(
        await target.customSelect('SELECT * FROM app_metadata').get(),
        isEmpty,
      );
    },
  );

  test(
    'missing profile files and cyclic hierarchies are rejected before restore',
    () async {
      await source.customStatement(
        "INSERT INTO alters (system_id, name, avatar_path) VALUES (1, 'Alex', '/missing/private.jpg')",
      );
      var payload = await snapshots.capture({});
      await expectLater(snapshots.validate(payload), throwsFormatException);
      await source.customStatement('UPDATE alters SET avatar_path = NULL');
      await source.customStatement(
        "INSERT INTO subsystems (subsystem_id, system_id, parent_subsystem_id, name) VALUES (1, 1, 2, 'One'), (2, 1, 1, 'Two')",
      );
      payload = await snapshots.capture({});
      await expectLater(snapshots.validate(payload), throwsFormatException);
    },
  );
}
