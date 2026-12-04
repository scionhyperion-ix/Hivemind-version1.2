import 'package:drift/drift.dart';
import 'dart:convert';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:multiplicity/database/database.dart';
import 'package:multiplicity/services/import_service.dart';
import 'package:multiplicity/services/data_maintenance.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late ImportService service;
  setUp(() {
    DataMaintenance.instance.working = false;
    DataMaintenance.instance.needsRecovery = false;
    DataMaintenance.instance.notice = null;
    db = AppDatabase.forTesting(NativeDatabase.memory());
    service = ImportService(database: db);
  });
  tearDown(() => db.close());

  test(
    'provider IDs prevent duplicates across renamed exports without overwriting local changes',
    () async {
      final original = jsonEncode({
        'members': [
          {'id': 'abcde', 'name': 'Alex'},
        ],
      });
      expect((await service.importFromPluralKitJson(original)).success, true);
      await db.customStatement("UPDATE alters SET name = 'Local name'");
      expect(
        (await service.importFromPluralKitJson(
          jsonEncode({
            'members': [
              {'id': 'abcde', 'name': 'Remote rename'},
            ],
          }),
        )).success,
        true,
      );
      expect((await db.select(db.alters).get()).single.name, 'Local name');
    },
  );

  test('distinct provider IDs sharing a name remain separate', () async {
    final data = jsonEncode({
      'members': [
        {'id': 'abcde', 'name': 'Alex'},
        {'id': 'fghij', 'name': 'Alex'},
      ],
    });
    expect((await service.importFromPluralKitJson(data)).success, true);
    expect((await service.importFromPluralKitJson(data)).success, true);
    expect(await db.select(db.alters).get(), hasLength(2));
  });

  test('Tupperbox imports with and without IDs are repeatable', () async {
    final data = jsonEncode({
      'tuppers': [
        {'id': 123, 'name': 'One'},
        {'name': 'Two', 'avatar': 'https://example.com/a.png'},
      ],
    });
    expect((await service.importFromTupperbox(data)).success, true);
    expect((await service.importFromTupperbox(data)).success, true);
    expect(await db.select(db.alters).get(), hasLength(2));
  });

  test(
    'invalid later records roll back the complete import and history',
    () async {
      final data = jsonEncode({
        'members': [
          {'id': 'good', 'name': 'Valid'},
          {'id': 'bad', 'name': 42},
        ],
      });
      expect((await service.importFromPluralKitJson(data)).success, false);
      expect(await db.select(db.alters).get(), isEmpty);
      expect(
        await db.customSelect('SELECT * FROM import_records').get(),
        isEmpty,
      );
    },
  );

  test(
    'Simply Plural preserves multiple groups and does not duplicate data',
    () async {
      final groups = [
        {
          'id': 'g1',
          'content': {
            'name': 'One',
            'members': ['m1'],
          },
        },
        {
          'id': 'g2',
          'content': {
            'name': 'Two',
            'members': ['m1'],
          },
        },
      ];
      final fields = [
        {
          'id': 'f1',
          'content': {'name': 'Role'},
        },
      ];
      final members = [
        {
          'id': 'm1',
          'content': {'name': 'Alex'},
        },
      ];
      expect(
        (await service.importSimplyPluralData(
          'system',
          groups,
          fields,
          members,
        )).success,
        true,
      );
      expect(
        (await service.importSimplyPluralData(
          'system',
          groups,
          fields,
          members,
        )).success,
        true,
      );
      expect(await db.select(db.alters).get(), hasLength(1));
      expect(await db.select(db.subsystems).get(), hasLength(2));
      expect(await db.select(db.alterSubsystems).get(), hasLength(2));
      expect(await db.select(db.customFields).get(), hasLength(2));
    },
  );

  test('API failures leave groups and fields untouched', () async {
    final client = MockClient((request) async {
      if (request.url.path.endsWith('/me')) {
        return http.Response('{"uid":"system"}', 200);
      }
      if (request.url.path.contains('/groups/')) {
        return http.Response('[{"id":"g1","content":{"name":"One"}}]', 200);
      }
      return http.Response('Unavailable', 503);
    });
    final importer = ImportService(database: db, client: client);
    expect(
      (await importer.importFromSimplyPlural('test-token')).success,
      false,
    );
    expect(await db.select(db.subsystems).get(), isEmpty);
    expect(await db.select(db.customFields).get(), isEmpty);
    client.close();
  });
  for (final provider in ['PluralKit', 'Simply Plural']) {
    test(
      '$provider rejects a delayed response after local data replacement',
      () async {
        final delayed = ImportService(
          database: db,
          client: MockClient((request) async {
            if (request.url.path.endsWith('/members') ||
                request.url.path.contains('/members/')) {
              DataMaintenance.instance.begin();
              DataMaintenance.instance.finish(refresh: true);
              return http.Response(
                jsonEncode(
                  provider == 'PluralKit'
                      ? [
                          {'id': 'remote', 'name': 'Should not return'},
                        ]
                      : [
                          {
                            'id': 'remote',
                            'content': {'name': 'Should not return'},
                          },
                        ],
                ),
                200,
              );
            }
            if (request.url.path.endsWith('/me')) {
              return http.Response('{"uid":"system"}', 200);
            }
            if (request.url.path.contains('/groups/') ||
                request.url.path.contains('/customFields/')) {
              return http.Response('[]', 200);
            }
            return http.Response('{}', 200);
          }),
        );
        final result = provider == 'PluralKit'
            ? await delayed.importFromPluralKit('test')
            : await delayed.importFromSimplyPlural('test');
        expect(result.success, false);
        expect(result.message, contains('App data changed'));
        expect(await db.select(db.alters).get(), isEmpty);
        expect(
          await db.customSelect('SELECT * FROM import_records').get(),
          isEmpty,
        );
      },
    );
  }

  test('imports cannot start during maintenance', () async {
    DataMaintenance.instance.begin();
    final result = await service.importFromTupperbox(
      '[{"id":1,"name":"Blocked"}]',
    );
    expect(result.success, false);
    expect(await db.select(db.alters).get(), isEmpty);
    DataMaintenance.instance.finish();
  });
}
